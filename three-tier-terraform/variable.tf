variable "aws_region" {
  description = "AWS region for this environment."
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  type    = string
  default = "three-tier"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Use two AZs in the selected region."
  type        = list(string)
  default     = ["ap-southeast-2a", "ap-southeast-2b"]
}

variable "eks_cluster_version" {
  description = "Choose an EKS version currently supported in your region."
  type        = string
  default     = "1.33"
}

variable "eks_node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "eks_node_desired_size" {
  type    = number
  default = 2
}

variable "eks_node_min_size" {
  type    = number
  default = 2
}

variable "eks_node_max_size" {
  type    = number
  default = 3
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "db_name" {
  type    = string
  default = "appdb"
}

variable "db_username" {
  type    = string
  default = "appadmin"
}

variable "db_engine_version" {
  description = "Optional exact PostgreSQL engine version. Null lets AWS choose its current default."
  type        = string
  default     = null
}

variable "jenkins_iam_principal_arn" {
  description = "Optional IAM user/role ARN for Jenkins or your admin workstation to access EKS."
  type        = string
  default     = ""
}

variable "allowed_admin_cidrs" {
  description = "Public IP CIDRs allowed to reach the EKS public API endpoint. Replace with your IP/32."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
