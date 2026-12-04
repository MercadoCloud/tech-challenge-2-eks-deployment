pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        AWS_DEFAULT_REGION = 'us-east-2'
        AWS_ACCOUNT_ID = '457106204213'
        ECR_REPOSITORY = '457106204213.dkr.ecr.us-east-2.amazonaws.com/tech-challenge-2-app'
        EKS_CLUSTER_NAME = 'tech-challenge-2-eks'
        HELM_RELEASE = 'tech-challenge-2'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Verify Tools') {
            steps {
                sh '''
                    aws sts get-caller-identity
                    docker --version
                    kubectl version --client
                    helm version
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build -f docker/Dockerfile \
                      -t "$ECR_REPOSITORY:$BUILD_NUMBER" .
                '''
            }
        }

        stage('Push Image to Amazon ECR') {
            steps {
                sh '''
                    aws ecr get-login-password --region "$AWS_DEFAULT_REGION" |
                      docker login --username AWS --password-stdin \
                      "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com"

                    docker push "$ECR_REPOSITORY:$BUILD_NUMBER"
                '''
            }
        }

        stage('Deploy to Amazon EKS') {
            steps {
                sh '''
                    aws eks update-kubeconfig \
                      --region "$AWS_DEFAULT_REGION" \
                      --name "$EKS_CLUSTER_NAME"

                    helm upgrade --install "$HELM_RELEASE" \
                      ./helm/tech-challenge-2 \
                      --namespace default \
                      --set image.repository="$ECR_REPOSITORY" \
                      --set-string image.tag="$BUILD_NUMBER" \
                      --wait --timeout 5m

                    kubectl get pods,services,hpa -n default
                '''
            }
        }
    }
}
