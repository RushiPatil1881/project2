
pipeline {
    agent any

    environment {
        AWS_REGION = 'us-east-1'
        AWS_ACCOUNT_ID = '292718261051'
        ECR_REPO = 'hello-world'
        EKS_CLUSTER = 'game1'
        IMAGE_TAG = "${GIT_COMMIT}"
    }

    stages {

        stage('Git Checkout') {
            steps {
                git branch: 'master',
                    url: 'https://github.com/RushiPatil1881/project2.git'
            }
        }


        stage('Docker Build') {
            steps {
                sh '''
                docker build -t $ECR_REPO:$IMAGE_TAG \
                  -f Dockerfile .
                '''
            }
        }


        stage('Push Image to ECR') {
            steps {
                withAWS(
                    credentials: 'aws-creds',
                    region: "${AWS_REGION}"
                ) {
                    sh '''
                    aws ecr get-login-password \
                    --region $AWS_REGION |
                    docker login --username AWS \
                    --password-stdin \
                    $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

                    docker tag $ECR_REPO:$IMAGE_TAG \
                    $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO:$IMAGE_TAG

                    docker push \
                    $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO:$IMAGE_TAG
                    '''
                }
            }
        }

        stage('Deploy to EKS') {
            steps {
                sh '''
                aws eks update-kubeconfig \
                  --region $AWS_REGION \
                  --name $EKS_CLUSTER

                kubectl set image deployment/devops-app \
                  devops-app=$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO:$IMAGE_TAG

                kubectl rollout status deployment/devops-app
                '''
            }
        }
    }

    post {
        success {
            echo 'Application deployed successfully!'
        }
        failure {
            echo 'CI/CD pipeline failed!'
        }
    }
}

