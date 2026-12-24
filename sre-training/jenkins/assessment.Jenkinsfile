pipeline {
    agent { label 'linux-lab' }

    parameters {
        string(name: 'OWNER', defaultValue: 'ritika', description: 'Lab owner name')
        string(name: 'APP_PORT', defaultValue: '8080', description: 'Application port')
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
