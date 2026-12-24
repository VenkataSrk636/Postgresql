pipeline {
    agent any
    options { disableConcurrentBuilds() }
    parameters {
        choice(name: 'TARGET', choices: ['TEST_ONLY', 'DEV', 'QA', 'UAT', 'PROD'],
               description: 'Run isolated tests or deploy to one approved environment')
    }
    stages {
        stage('Test migrations') {
            steps { sh './scripts/test.sh' }
        }
        stage('Deploy') {
            when { allOf { branch 'main'; expression { params.TARGET != 'TEST_ONLY' } } }
            steps {
                script {
                    def target = params.TARGET
                    def db = [
                        string(credentialsId: "employee-${target}-url", variable: 'LIQUIBASE_COMMAND_URL'),
                        usernamePassword(credentialsId: "employee-${target}-db",
                            usernameVariable: 'LIQUIBASE_COMMAND_USERNAME',
                            passwordVariable: 'LIQUIBASE_COMMAND_PASSWORD')
                    ]
                    withCredentials(db) {
                        sh './scripts/liquibase.sh validate && ./scripts/liquibase.sh update-sql'
                    }
                    timeout(time: 30, unit: 'MINUTES') {
                        input message: "Apply reviewed SQL to ${target} at ${env.GIT_COMMIT}?"
                    }
                    withCredentials(db) {
                        sh './scripts/liquibase.sh update'
                    }
                }
            }
        }
    }
}
