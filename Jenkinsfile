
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
                        export AZURE_CONFIG_DIR="$(mktemp -d)"
                        trap 'az logout >/dev/null 2>&1 || true; rm -rf "$AZURE_CONFIG_DIR"' EXIT

                        az login \
                          --service-principal \
                          --username "$ARM_CLIENT_ID" \
                          --password "$ARM_CLIENT_SECRET" \
                          --tenant "$ARM_TENANT_ID" \
                          --output none

                        az account show \
                          --subscription "$ARM_SUBSCRIPTION_ID" \
                          --query "{Subscription:name, State:state}" \
                          --output table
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
    }

    post {
        success {
            echo 'Terraform CI and Plan completed successfully!'

            archiveArtifacts artifacts: 'terraform/.terraform.lock.hcl,terraform/tfplan',
                             fingerprint: true
        }

        failure {
            echo 'Pipeline failed. Check the console output.'
        }
    }
}
