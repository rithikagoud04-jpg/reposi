pipeline {
    agent { label 'linux-lab' }

    parameters {
        string(name: 'OWNER', defaultValue: 'ritika', description: 'Lab owner name')
        string(name: 'APP_PORT', defaultValue: '8080', description: 'Application port')
        string(name: 'SONAR_URL', defaultValue: 'http://16.112.33.126:9000', description: 'SonarQube URL')
    }

    stages {
        stage('Test') {
            steps {
                sh '''
                    APP_DIR=$(find . -maxdepth 3 -name "requirements.txt" -printf "%h\\n" | head -n 1)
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
                withCredentials([string(credentialsId: 'rithika-sonar-2026', variable: 'SONAR_TOKEN')]) {
                    sh '''
                        APP_DIR=$(find . -maxdepth 3 -name "requirements.txt" -printf "%h\\n" | head -n 1)
                        cd "${APP_DIR:-.}"
                        sonar-scanner \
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
                withCredentials([string(credentialsId: 'rithika-sonar-2026', variable: 'SONAR_TOKEN')]) {
                    sh '''
                        sleep 5
                        QG_STATUS=$(curl -s -u "${SONAR_TOKEN}:" "${SONAR_URL}/api/qualitygates/project_status?projectKey=sre-lab-${OWNER}" | grep -o '"status":"[^"]*"' | head -n 1 | cut -d'"' -f4)
                        COV=$(curl -s -u "${SONAR_TOKEN}:" "${SONAR_URL}/api/measures/component?component=sre-lab-${OWNER}&metricKeys=coverage" | grep -o '"value":"[^"]*"' | head -n 1 | cut -d'"' -f4)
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
                failure {
                    script {
                        currentBuild.result = 'UNSTABLE'
                    }
                }
            }
        }

        stage('Package') {
            steps {
                sh '''
                    APP_DIR=$(find . -maxdepth 3 -name "requirements.txt" -printf "%h\\n" | head -n 1)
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