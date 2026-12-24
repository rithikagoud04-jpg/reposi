pipeline {
agent { label 'linux-lab' }
stages {
stage('Checkout') {
steps {
git branch: 'master', url: 'https://github.com/sujitgh/devops-lab.git'
}
}
stage('Test') {
steps {
sh 'python3 -m venv .venv && .venv/bin/pip install -r requirements.txt coverage && .venv/bin/coverage run --source=app -m unittest discover && .venv/bin/coverage xml'
}
}
stage('SonarQube') {
environment {
SONAR_TOKEN = credentials('sonar-token')
}
steps {
script {
def rc = sh(returnStatus: true, script: '''
set +x
sonar-scanner -Dsonar.host.url="$LAB_SONAR_URL" -Dsonar.projectKey=sre-lab-user14 -Dsonar.python.coverage.reportPaths=coverage.xml -Dsonar.qualitygate.wait=true
''')
if (rc != 0) {
unstable('Quality gate or analysis failed. No promotion.')
}
}
}
}
}
}