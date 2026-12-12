pipeline {
    agent any

    parameters {
        choice(name: 'ACTION', choices: ['init', 'plan', 'apply', 'destroy'], description: 'Terraform action')
        choice(name: 'ENV_FILE', choices: ['environments/dev.tfvars'], description: 'Environment file')
    }

    environment {
        TF_DIR = 'infra'
    }

    stages {
        stage('Check Secret') {
            steps {
                withCredentials([string(credentialsId: 'terraform-lab-token', variable: 'LAB_TOKEN')]) {
                    powershell '$ErrorActionPreference = "Stop"; if ([string]::IsNullOrEmpty($env:LAB_TOKEN)) { exit 1 }; Write-Host "Credential loaded safely."'
                }
            }
        }

        stage('Init & Validate') {
            steps {
                powershell '$ErrorActionPreference = "Stop"; Set-Location $env:TF_DIR; terraform init -backend=false -input=false; terraform validate'
            }
        }

        stage('Plan') {
            when { expression { params.ACTION == 'plan' } }
            steps {
                powershell '$ErrorActionPreference = "Stop"; Set-Location $env:TF_DIR; terraform plan -input=false -var-file="$($params.ENV_FILE)"'
            }
        }

        stage('Apply') {
            when { expression { params.ACTION == 'apply' } }
            steps {
                input message: 'Approve terraform apply?', ok: 'Approve'
                powershell '$ErrorActionPreference = "Stop"; Set-Location $env:TF_DIR; terraform apply -input=false -auto-approve -var-file="$($params.ENV_FILE)"'
            }
        }

        stage('Destroy') {
            when { expression { params.ACTION == 'destroy' } }
            steps {
                input message: 'Approve terraform destroy?', ok: 'Approve'
                powershell '$ErrorActionPreference = "Stop"; Set-Location $env:TF_DIR; terraform destroy -input=false -auto-approve -var-file="$($params.ENV_FILE)"'
            }
        }
    }

    post {
        success {
            echo "RESULT: SUCCESS for action ${params.ACTION}"
        }
        failure {
            echo "RESULT: FAILURE for action ${params.ACTION}"
        }
        aborted {
            echo "RESULT: ABORTED for action ${params.ACTION}"
        }
    }
}