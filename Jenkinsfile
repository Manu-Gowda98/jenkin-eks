pipeline {
  agent any
  options {
    timestamps()
    disableConcurrentBuilds()
  }
  environment {
    AWS_REGION = 'ap-southeast-2'
    EKS_CLUSTER = 'three-tier-dev-eks'
    ECR_REGISTRY = 'REPLACE_WITH_ACCOUNT_ID.dkr.ecr.ap-southeast-2.amazonaws.com'
    FRONTEND_REPO = 'three-tier-dev-frontend'
    BACKEND_REPO = 'three-tier-dev-backend'
    K8S_NAMESPACE = 'three-tier'
  }
  stages {
    stage('Checkout') {
      steps { checkout scm }
    }
    stage('Test backend syntax') {
      steps {
        sh 'python3 -m py_compile application/backend/source-code/app.py'
      }
    }
    stage('Build images') {
      steps {
        script {
          env.IMAGE_TAG = sh(script: 'git rev-parse --short=12 HEAD', returnStdout: true).trim()
          sh '''
            docker build -t ${ECR_REGISTRY}/${FRONTEND_REPO}:${IMAGE_TAG} application/frontend
            docker build -t ${ECR_REGISTRY}/${BACKEND_REPO}:${IMAGE_TAG} application/backend
          '''
        }
      }
    }
    stage('Push images to ECR') {
      steps {
        sh '''
          aws ecr get-login-password --region ${AWS_REGION} |
            docker login --username AWS --password-stdin ${ECR_REGISTRY}
          docker push ${ECR_REGISTRY}/${FRONTEND_REPO}:${IMAGE_TAG}
          docker push ${ECR_REGISTRY}/${BACKEND_REPO}:${IMAGE_TAG}
        '''
      }
    }
    stage('Deploy to EKS') {
      steps {
        sh '''
          aws eks update-kubeconfig --region ${AWS_REGION} --name ${EKS_CLUSTER}
          kubectl set image deployment/frontend frontend=${ECR_REGISTRY}/${FRONTEND_REPO}:${IMAGE_TAG} -n ${K8S_NAMESPACE}
          kubectl set image deployment/backend backend=${ECR_REGISTRY}/${BACKEND_REPO}:${IMAGE_TAG} -n ${K8S_NAMESPACE}
          kubectl rollout status deployment/frontend -n ${K8S_NAMESPACE} --timeout=180s
          kubectl rollout status deployment/backend -n ${K8S_NAMESPACE} --timeout=180s
          kubectl get pods,services,ingress -n ${K8S_NAMESPACE}
        '''
      }
    }
  }
  post {
    always { sh 'docker image prune -f || true' }
    failure { echo 'Pipeline failed. Check Jenkins logs and Kubernetes rollout status.' }
  }
}
