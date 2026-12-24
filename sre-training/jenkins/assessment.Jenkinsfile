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
                python3 -m pip install --upgrade pip pytest pytest-cov || true
                pytest --cov=. --cov-report=xml:coverage.xml
                '''
            }
        }

        stage('Package') {
            steps {
                sh '''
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
