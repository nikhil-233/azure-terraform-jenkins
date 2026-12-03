
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {

        stage('Terraform Version') {
            steps {
                sh 'terraform version'
            }
        }

        stage('Azure Authentication Test') {
            steps {
                withCredentials([
                    string(credentialsId: 'arm-client-id',
                           variable: 'ARM_CLIENT_ID'),
                    string(credentialsId: 'arm-client-secret',
                           variable: 'ARM_CLIENT_SECRET'),
                    string(credentialsId: 'arm-tenant-id',
                           variable: 'ARM_TENANT_ID'),
                    string(credentialsId: 'arm-subscription-id',
                           variable: 'ARM_SUBSCRIPTION_ID')
                ]) {
                    sh '''
                        set +x

                        az login \
                          --service-principal \
                          --username "$ARM_CLIENT_ID" \
                          --password "$ARM_CLIENT_SECRET" \
                          --tenant "$ARM_TENANT_ID" \
                          --output none

                        az account set \
                          --subscription "$ARM_SUBSCRIPTION_ID"

                        az account show \
                          --query "{Subscription:name, State:state}" \
                          --output table

                        az logout
                    '''
                }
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
                    withCredentials([
                        string(credentialsId: 'arm-client-id',
                               variable: 'ARM_CLIENT_ID'),
                        string(credentialsId: 'arm-client-secret',
                               variable: 'ARM_CLIENT_SECRET'),
                        string(credentialsId: 'arm-tenant-id',
                               variable: 'ARM_TENANT_ID'),
                        string(credentialsId: 'arm-subscription-id',
                               variable: 'ARM_SUBSCRIPTION_ID')
                    ]) {
                        sh '''
                            set +x

                            export ARM_USE_CLI=false
                            export ARM_USE_OIDC=false

                            terraform init \
                              -reconfigure \
                              -backend-config=backend-dev.hcl \
                              -input=false
                        '''
                    }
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

        stage('Terraform Plan') {
            steps {
                dir('terraform') {
                    withCredentials([
                        string(credentialsId: 'arm-client-id',
                               variable: 'ARM_CLIENT_ID'),
                        string(credentialsId: 'arm-client-secret',
                               variable: 'ARM_CLIENT_SECRET'),
                        string(credentialsId: 'arm-tenant-id',
                               variable: 'ARM_TENANT_ID'),
                        string(credentialsId: 'arm-subscription-id',
                               variable: 'ARM_SUBSCRIPTION_ID'),
                        string(credentialsId: 'vm-admin-password',
                               variable: 'TF_VAR_admin_password')
                    ]) {
                        sh '''
                            set +x

                            export ARM_USE_CLI=false
                            export ARM_USE_OIDC=false

                            terraform plan \
                              -input=false \
                              -out=tfplan
                        '''
                    }
                }
            }
        }

        stage('Approve Terraform Apply') {
            steps {
                input message: 'Review the Terraform plan. Approve creation of the Azure resources?',
                      ok: 'Approve and Deploy'
            }
        }

        stage('Terraform Apply') {
            steps {
                dir('terraform') {
                    withCredentials([
                        string(credentialsId: 'arm-client-id',
                               variable: 'ARM_CLIENT_ID'),
                        string(credentialsId: 'arm-client-secret',
                               variable: 'ARM_CLIENT_SECRET'),
                        string(credentialsId: 'arm-tenant-id',
                               variable: 'ARM_TENANT_ID'),
                        string(credentialsId: 'arm-subscription-id',
                               variable: 'ARM_SUBSCRIPTION_ID')
                    ]) {
                        sh '''
                            set +x

                            export ARM_USE_CLI=false
                            export ARM_USE_OIDC=false

                            terraform apply \
                              -input=false \
                              tfplan
                        '''
                    }
                }
            }
        }
    }

    post {
        success {
            echo 'Terraform pipeline completed successfully!'
        }

        failure {
            echo 'Terraform pipeline failed. Check the Jenkins console output.'
        }

        always {
            archiveArtifacts(
                artifacts: 'terraform/.terraform.lock.hcl',
                fingerprint: true,
                allowEmptyArchive: true
            )
        }
    }
}
