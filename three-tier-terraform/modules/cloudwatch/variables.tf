variable "name" { type = string }
variable "eks_cluster_name" { type = string }
variable "rds_instance_id" { type = string }
variable "alb_arn_suffix" {
  type    = string
  default = ""
}
