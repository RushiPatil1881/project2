
pipeline {
    agent any

    environment {
        AWS_REGION     = 'us-east-1'
        AWS_ACCOUNT_ID = '292718261051'
        ECR_REPO       = 'hello-world'
        EKS_CLUSTER    = 'game1'
        IMAGE_TAG      = "${BUILD_NUMBER}"
        ECR_URL        = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
    }

    stages {

        // Stage 1: Git Checkout
        stage('Git Checkout') {
            steps {
                git branch: 'master',
                    url: 'https://github.com/RushiPatil1881/project2.git'
            }
        }

        // Stage 2: Docker Build
        stage('Docker Build') {
            steps {
                sh '''
                    echo "Building Docker image..."

                    docker build \
                        -t $ECR_REPO:$IMAGE_TAG \
                        -f Dockerfile .
                '''
            }
        }

        // Stage 3: Push Image to AWS ECR
        stage('Push Image to ECR') {
            steps {
                withAWS(
                    credentials: 'aws-creds',
                    region: "${AWS_REGION}"
                ) {
                    sh '''
                        echo "Logging in to AWS ECR..."

                        aws ecr get-login-password \
                            --region $AWS_REGION | \
                            docker login \
                                --username AWS \
                                --password-stdin $ECR_URL

                        echo "Tagging Docker image..."

                        docker tag \
                            $ECR_REPO:$IMAGE_TAG \
                            $ECR_URL/$ECR_REPO:$IMAGE_TAG

                        echo "Pushing Docker image to ECR..."

                        docker push \
                            $ECR_URL/$ECR_REPO:$IMAGE_TAG
                    '''
                }
            }
        }

        // Stage 4: Deploy to EKS
        stage('Deploy to EKS') {
            steps {
                withAWS(
                    credentials: 'aws-creds',
                    region: "${AWS_REGION}"
                ) {
                    sh '''
                        echo "Checking AWS identity..."
                        aws sts get-caller-identity

                        echo "Connecting to EKS..."
                        aws eks update-kubeconfig \
                            --region $AWS_REGION \
                            --name $EKS_CLUSTER

                        echo "Checking EKS nodes..."
                        kubectl get nodes

                        echo "Creating or updating Kubernetes deployment..."
                        kubectl apply -f deployment.yaml
			kubectl apply -f service.yaml

                        echo "Updating application image..."
                        kubectl set image deployment/devops-app \
                            devops-app=$ECR_URL/$ECR_REPO:$IMAGE_TAG

                        echo "Waiting for deployment rollout..."
                        kubectl rollout status deployment/devops-app \
                            --timeout=300s

                        echo "Checking deployments..."
                        kubectl get deployments

                        echo "Checking pods..."
                        kubectl get pods -o wide

                        echo "EKS deployment completed successfully!"
                    '''
                }
            }
        }
    }

    // Post Build Actions
    post {
        success {
            echo 'Application deployed successfully to EKS!'
        }

        failure {
            echo 'CI/CD pipeline failed!'
        }

        always {
            echo 'Jenkins pipeline execution completed.'
        }
    }
}

