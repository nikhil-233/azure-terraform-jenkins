pipeline {
    agent any

    options {
        timestamps()
    }

    stages {

        stage('Terraform Version') {
            steps {
                sh 'terraform version'
            }
        }

        stage('Terraform Format Check') {
            steps {
                dir('terraform') {
                    sh 'terraform fmt -check -recursive'
                }
            }
        }

        stage('Terraform Init') {
            steps {
                dir('terraform') {
                    sh 'terraform init -backend=false -input=false'
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                dir('terraform') {
                    sh 'terraform validate'
                }
            }
        }
    }

    post {
        success {
            echo 'Terraform CI pipeline completed successfully!'

            archiveArtifacts artifacts: 'terraform/.terraform.lock.hcl',
                             fingerprint: true
        }

        failure {
            echo 'Terraform CI pipeline failed. Check the console output.'
        }
    }
}

