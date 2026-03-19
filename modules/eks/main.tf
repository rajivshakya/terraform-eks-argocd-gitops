#############################################
# LOCAL VALUES (ADD THIS AT TOP)
#############################################

locals {
  env = terraform.workspace

  cluster_name = "${var.project_name}-${local.env}"

  common_tags = {
    Environment = local.env
    Project     = var.project_name
  }
}

#############################################
# EKS Cluster
#############################################

resource "aws_eks_cluster" "this" {
  name     = local.cluster_name
  role_arn = var.cluster_role_arn

  version = "1.29"

  vpc_config {
    subnet_ids = var.private_subnet_ids

    endpoint_private_access = true
    endpoint_public_access  = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.cluster_name}-eks"
  })
}

#############################################
# EKS Node Group (ADD THIS)
#############################################

resource "aws_eks_node_group" "this" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "${local.cluster_name}-ng"

  node_role_arn = var.node_group_role_arn
  subnet_ids    = var.private_subnet_ids

  ##################################
  # Instance Config
  ##################################
  instance_types = ["t3.medium"]
  ami_type       = "AL2_x86_64"
  capacity_type  = "ON_DEMAND"
  disk_size      = 20

  ##################################
  # Scaling
  ##################################
  scaling_config {
    desired_size = 2
    max_size     = 3
    min_size     = 1
  }

  ##################################
  # Update strategy
  ##################################
  update_config {
    max_unavailable = 1
  }

  depends_on = [
    aws_eks_cluster.this
  ]

  tags = merge(local.common_tags, {
    Name = "${local.cluster_name}-node-group"
  })
}