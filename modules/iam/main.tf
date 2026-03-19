########################################
# LOCAL VALUES (ENVIRONMENT AWARE)
########################################
locals {
  env = terraform.workspace

  common_tags = {
    Environment = local.env
    Project     = var.project_name
  }
}

########################################
# EKS CLUSTER IAM ROLE
########################################
resource "aws_iam_role" "tcl_uk_eks_cluster_role" {
  name = "${var.project_name}-${local.env}-tcl_uk_eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = local.common_tags
}

########################################
# ATTACH POLICY TO EKS CLUSTER ROLE
########################################
resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  role       = aws_iam_role.tcl_uk_eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

########################################
# NODE GROUP IAM ROLE
########################################
resource "aws_iam_role" "tcl_uk_node_group_role" {
  name = "${var.project_name}-${local.env}-tcl_uk_node-group-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = local.common_tags
}

########################################
# ATTACH POLICIES TO NODE GROUP ROLE
########################################

# Worker Node Policy
resource "aws_iam_role_policy_attachment" "worker_node_policy" {
  role       = aws_iam_role.tcl_uk_node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

# ECR Read Policy
resource "aws_iam_role_policy_attachment" "ecr_read_policy" {
  role       = aws_iam_role.tcl_uk_node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# CNI Policy
resource "aws_iam_role_policy_attachment" "cni_policy" {
  role       = aws_iam_role.tcl_uk_node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}