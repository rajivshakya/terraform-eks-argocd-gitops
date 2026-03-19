#############################################
# Input Variables
#############################################

variable "project_name" {
  description = "Project name (same as VPC module)"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for EKS"
  type        = list(string)
}

variable "cluster_role_arn" {
  description = "IAM Role ARN for EKS Cluster"
  type        = string
}

variable "node_role_arn" {
  description = "IAM Role ARN for Node Group"
  type        = string
}
variable "node_group_role_arn" {
  description = "IAM Role ARN for Node Group"
  type        = string
}

