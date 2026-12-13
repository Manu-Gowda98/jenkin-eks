# Three-tier application starter

## Application
- Frontend: NGINX static page on TCP 3000; calls `/api/health`.
- Backend: Flask + Gunicorn on TCP 8080; `/api/health` and `/api/db-check`.
- Database: PostgreSQL RDS; backend reads connection settings from ConfigMap and Secret.

## Before deployment
1. Replace `FRONTEND_ECR_IMAGE` and `BACKEND_ECR_IMAGE` in the two Deployment files with full ECR image URIs and immutable tags.
2. Replace the DB endpoint in `Kubernetes/configmap.yaml`.
3. For a lab only, set the values in `Kubernetes/secret.yaml`. Do not commit real credentials.
4. Replace `10.0.0.0/16` with your VPC CIDR and `10.0.20.0/24` with actual RDS subnet CIDR(s).
5. Replace the account ID, ECR repo names and EKS cluster name in `Jenkinsfile`.

## Build and push manually
```bash
aws ecr get-login-password --region ap-southeast-2 | docker login --username AWS --password-stdin ACCOUNT_ID.dkr.ecr.ap-southeast-2.amazonaws.com
docker build -t three-tier-dev-frontend:dev application/frontend
docker tag three-tier-dev-frontend:dev ACCOUNT_ID.dkr.ecr.ap-southeast-2.amazonaws.com/three-tier-dev-frontend:dev
docker push ACCOUNT_ID.dkr.ecr.ap-southeast-2.amazonaws.com/three-tier-dev-frontend:dev
docker build -t three-tier-dev-backend:dev application/backend
docker tag three-tier-dev-backend:dev ACCOUNT_ID.dkr.ecr.ap-southeast-2.amazonaws.com/three-tier-dev-backend:dev
docker push ACCOUNT_ID.dkr.ecr.ap-southeast-2.amazonaws.com/three-tier-dev-backend:dev
```

## Deploy
Ensure AWS Load Balancer Controller is installed, EKS IAM access is configured, and Metrics Server is available for HPA.
```bash
aws eks update-kubeconfig --region ap-southeast-2 --name three-tier-dev-eks
kubectl apply -f Kubernetes/namespace.yaml
kubectl apply -f Kubernetes/configmap.yaml
kubectl apply -f Kubernetes/secret.yaml
kubectl apply -f Kubernetes/frontend-deployment.yaml
kubectl apply -f Kubernetes/frontend-service.yaml
kubectl apply -f Kubernetes/backend-deployment.yaml
kubectl apply -f Kubernetes/backend-service.yaml
kubectl apply -f Kubernetes/ingress.yaml
kubectl apply -f Kubernetes/network-policy.yaml
kubectl apply -f Kubernetes/rbac.yaml
kubectl apply -f Kubernetes/hpa.yaml
kubectl get all -n three-tier
kubectl get ingress -n three-tier
```

## Jenkins prerequisites
Jenkins agent needs Git, Docker, AWS CLI, kubectl and Python 3. Its IAM role needs ECR push permissions and EKS access. Configure an EKS access entry for the Jenkins IAM principal with Kubernetes group `three-tier-deployers` to match `rbac.yaml`. Prefer an EC2 instance profile or short-lived credentials over static AWS keys.

## Important
- NetworkPolicy enforcement requires a NetworkPolicy-capable CNI configuration. Validate EKS VPC CNI network-policy support before relying on these policies.
- The frontend ingress CIDR is a starter allowance; validate the actual ALB-to-pod source path and tighten it.
- NetworkPolicy does not replace RDS Security Groups. Permit PostgreSQL from the actual EKS workload network path at the RDS SG.
- ALB Ingress requires AWS Load Balancer Controller and its IAM role. HTTPS requires an ACM certificate and HTTPS listener configuration.
- HPA requires Metrics Server. Container Insights/CloudWatch Observability is a separate installation.
- Kubernetes Secret manifests are not a safe place for real credentials in Git. Use Secrets Manager with EKS Pod Identity/IRSA and External Secrets Operator or Secrets Store CSI Driver.
- The sample Role grants secret read access to the deployer group; narrow it if Jenkins does not need to read Secrets.
