########################################
# OUTPUTS
########################################

output "eks_cluster_role_arn" {
  description = "EKS Cluster Role ARN"
  value       = aws_iam_role.tcl_uk_eks_cluster_role.arn
}

output "node_group_role_arn" {
  description = "Node Group Role ARN"
  value       = aws_iam_role.tcl_uk_node_group_role.arn
}
