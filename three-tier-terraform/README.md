# Three-tier application Terraform foundation

This repository creates a baseline AWS foundation for a three-tier application:
- VPC with public, private-app and private-database subnets across two AZs
- One NAT Gateway (cost-saving for a lab; not full AZ-level NAT resilience)
- Security groups for ALB, EKS worker nodes and RDS
- IAM roles for EKS control plane and managed worker nodes
- Two ECR repositories (frontend/backend), scan-on-push and lifecycle policies
- EKS cluster and managed node group
- Private PostgreSQL RDS with AWS-managed master password in Secrets Manager
- CloudWatch EKS control-plane log group, RDS CPU alarm and dashboard

## Before you run

1. Install Terraform, AWS CLI and configure credentials (`aws configure` or an assumed role).
2. Create the S3 state bucket first. Enable versioning and default encryption on it.
3. Replace the bucket name in `backend.tf`. The S3 backend uses native lock files (`use_lockfile = true`).
4. Copy `terraform.tfvars.example` to `terraform.tfvars`.
5. Replace `YOUR_PUBLIC_IP/32` with your public IP CIDR. Avoid leaving `0.0.0.0/0` for the EKS API.
6. Confirm the EKS Kubernetes version and PostgreSQL engine version are supported in your selected AWS region.
7. Ensure your AWS identity has permissions to create VPC, IAM, EKS, EC2, ECR, RDS, Secrets Manager and CloudWatch resources.

## Commands

```bash
terraform fmt -recursive
terraform init
terraform validate
terraform plan
terraform apply
```

After the cluster is created:

```bash
aws eks update-kubeconfig --region ap-southeast-2 --name three-tier-dev-eks
kubectl get nodes
```

## Important notes / production hardening

- This is a learning baseline, not a complete production landing zone.
- One NAT Gateway reduces cost but is a single-AZ dependency. Production normally uses one NAT Gateway per AZ or a deliberate egress design.
- EKS public endpoint is enabled and restricted by `allowed_admin_cidrs`. Keep this to trusted IPs. For private-only access, use VPN/bastion/Direct Connect and disable public access.
- The worker-node security group allows VPC-CIDR ingress for a straightforward lab. Tighten ports and sources for production.
- The RDS security group allows PostgreSQL only from the EKS worker-node security group. Kubernetes NetworkPolicy is a separate control and must be enforced by a compatible CNI implementation.
- RDS master credentials are managed by RDS and stored in Secrets Manager. Retrieve them at runtime using EKS Pod Identity/IRSA plus an External Secrets integration or Secrets Store CSI Driver. Do not put credentials in ConfigMaps or source control.
- The EKS node role has the standard CNI policy for a simple baseline. For production, move VPC CNI permissions to a dedicated IRSA/Pod Identity role and remove that policy from the node role.
- The EKS access entry is created only when `jenkins_iam_principal_arn` is set. The principal running Terraform still needs a way to administer the cluster. Add the appropriate access entry for your operator identity if required.
- The AWS Load Balancer Controller is not installed by this Terraform baseline. Install it separately using its official Helm chart and a dedicated IAM role (IRSA or EKS Pod Identity), then apply your Kubernetes Ingress.
- Container Insights / CloudWatch agent is not installed here. The dashboard includes an RDS metric and an EKS metric; install the CloudWatch Observability add-on or Container Insights components to collect workload/pod metrics.
- The ALB security group is created but not yet attached to an ALB. Configure the controller/Ingress annotations to use it if desired.
- `skip_final_snapshot = true` and `deletion_protection = false` are lab defaults. Change these before production.
- The RDS database is single-AZ for lab cost control. Enable Multi-AZ for production.
- The `aws_eks_addon` resources use AWS-managed add-on defaults. Review add-on versions and compatibility before production.
- Terraform state can contain sensitive infrastructure metadata. Protect the state bucket with least-privilege IAM, versioning, encryption and access logging.

## Backend bootstrap note

The backend bucket must exist before `terraform init`; Terraform cannot create the S3 backend bucket using the same backend configuration during the initial initialization. Create it separately (or use a small bootstrap Terraform state/local state), then initialize this project.
