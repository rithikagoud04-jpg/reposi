pipeline {
    agent any

    parameters {
        string(name: 'OWNER', defaultValue: 'ritika', description: 'Lab owner name')
        string(name: 'APP_PORT', defaultValue: '8080', description: 'Application port')
        string(name: 'SONAR_URL', defaultValue: 'http://16.112.33.126:9000', description: 'SonarQube server URL')
    }

    stages {
        stage('Test') {
            steps {
                sh '''
                APP_DIR=$(find . -maxdepth 3 -name "requirements.txt" -printf "%h\n" | head -n 1)
                cd "${APP_DIR:-.}"
                python3 -m venv .venv
                . .venv/bin/activate
                pip install -q -r requirements.txt pytest pytest-cov
                python -m pytest --cov=. --cov-report=xml:coverage.xml
                '''
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh '''
                    APP_DIR=$(find . -maxdepth 3 -name "requirements.txt" -printf "%h\n" | head -n 1)
                    cd "${APP_DIR:-.}"
                    SCANNER=$(command -v sonar-scanner || find /opt /usr/local /var/lib/jenkins -name "sonar-scanner" 2>/dev/null | head -n 1)
                    "${SCANNER}" \
                      -Dsonar.host.url="${SONAR_URL}" \
                      -Dsonar.projectKey="sre-lab-${OWNER}" \
                      -Dsonar.projectName="sre-lab-${OWNER}" \
                      -Dsonar.sources=. \
                      -Dsonar.exclusions=".venv/**,**/__pycache__/**" \
                      -Dsonar.python.coverage.reportPaths=coverage.xml \
                      -Dsonar.token="${SONAR_TOKEN}"
                    '''
                }
            }
        }

        stage('Quality Gate') {
            steps {
                withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh '''
                    sleep 5
                    QG_STATUS=$(curl -s -u "${SONAR_TOKEN}:" "${SONAR_URL}/api/qualitygates/project_status?projectKey=sre-lab-${OWNER}" | python3 -c "import sys,json; print(json.load(sys.stdin).get('projectStatus',{}).get('status','ERROR'))")
                    COV=$(curl -s -u "${SONAR_TOKEN}:" "${SONAR_URL}/api/measures/component?component=sre-lab-${OWNER}&metricKeys=coverage" | python3 -c "import sys,json; m=json.load(sys.stdin).get('component',{}).get('measures',[]); print(m[0]['value'] if m else 'N/A')")
                    echo "Quality Gate Status: ${QG_STATUS}"
                    echo "SonarQube Coverage Value: ${COV}%"
                    if [ "${QG_STATUS}" != "OK" ]; then
                        echo "WARNING: Quality Gate failed (${QG_STATUS}). Build will NOT be promoted."
                        exit 2
                    fi
                    '''
                }
            }
            post {
                unsuccessful {
                    script {
                        currentBuild.result = 'UNSTABLE'
                    }
                }
            }
        }

        stage('Package') {
            steps {
                sh '''
                APP_DIR=$(find . -maxdepth 3 -name "requirements.txt" -printf "%h\n" | head -n 1)
                cd "${APP_DIR:-.}"
                PKG_NAME="sre-lab-${OWNER}-${BUILD_NUMBER}.tar.gz"
                tar -czf "${PKG_NAME}" app.py requirements.txt Dockerfile
                sha256sum "${PKG_NAME}" > "${PKG_NAME}.sha256"
                ls -lh "${PKG_NAME}" "${PKG_NAME}.sha256"
                cat "${PKG_NAME}.sha256"
                '''
            }
        }
    }
}