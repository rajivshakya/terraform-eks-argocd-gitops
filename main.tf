########################################
# VPC MODULE CALL
########################################

module "vpc" {
  source = "./modules/vpc"

  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
  azs             = var.azs
  project_name    = var.project_name
}


########################################
# IAM MODULE
########################################

module "iam" {
  source = "./modules/iam"

  project_name = var.project_name
}

########################################
# EKS MODULE
########################################


module "eks" {
  source = "./modules/eks"

  project_name = var.project_name

  private_subnet_ids = module.vpc.private_subnet_ids

  cluster_role_arn     = module.iam.eks_cluster_role_arn
  node_group_role_arn  = module.iam.node_group_role_arn
  node_role_arn = module.iam.node_group_role_arn
}

module "bastion" {
  source = "./modules/bastion"

  project_name = var.project_name

  vpc_id           = module.vpc.vpc_id
  public_subnet_id = module.vpc.public_subnet_ids[0]

  allowed_ip = var.allowed_ip

  key_name = var.key_name
}

# ArgoCd Module Call
/*module "argocd" {
  source = "./modules/argocd"

  cluster_name = module.eks.cluster_name
  region       = var.region
}*/


