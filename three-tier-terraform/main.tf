locals {
  name = "${var.project_name}-${var.environment}"
}

module "vpc" {
  source               = "./modules/vpc"
  name                 = local.name
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
}

module "security_group" {
  source       = "./modules/security-group"
  name         = local.name
  vpc_id       = module.vpc.vpc_id
  vpc_cidr     = var.vpc_cidr
}

module "iam" {
  source = "./modules/iam"
  name   = local.name
}

module "ecr" {
  source = "./modules/ecr"
  name   = local.name
}

module "eks" {
  source                 = "./modules/eks"
  name                   = local.name
  cluster_version        = var.eks_cluster_version
  private_subnet_ids     = module.vpc.private_app_subnet_ids
  cluster_role_arn       = module.iam.eks_cluster_role_arn
  node_role_arn          = module.iam.eks_node_role_arn
  node_security_group_id = module.security_group.eks_nodes_sg_id
  node_instance_types    = var.eks_node_instance_types
  node_desired_size      = var.eks_node_desired_size
  node_min_size          = var.eks_node_min_size
  node_max_size          = var.eks_node_max_size
  admin_principal_arn    = var.jenkins_iam_principal_arn
  public_access_cidrs    = var.allowed_admin_cidrs
}

resource "aws_vpc_security_group_ingress_rule" "rds_from_eks" {
  security_group_id            = module.security_group.rds_sg_id
  referenced_security_group_id = module.eks.cluster_security_group_id
  description                  = "PostgreSQL from EKS cluster security group"
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

module "rds" {
  source             = "./modules/rds"
  name               = local.name
  private_subnet_ids = module.vpc.private_db_subnet_ids
  rds_security_group_id = module.security_group.rds_sg_id
  db_name            = var.db_name
  db_username        = var.db_username
  db_instance_class  = var.db_instance_class
  db_engine_version  = var.db_engine_version
}

module "cloudwatch" {
  source            = "./modules/cloudwatch"
  name              = local.name
  eks_cluster_name  = module.eks.cluster_name
  rds_instance_id   = module.rds.db_instance_id
  alb_arn_suffix    = ""
}
