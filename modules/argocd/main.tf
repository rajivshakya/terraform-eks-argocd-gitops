#############################################
# EKS DATA SOURCE
#############################################

data "aws_eks_cluster" "eks" {
  name = var.cluster_name
}

data "aws_eks_cluster_auth" "eks" {
  name = var.cluster_name
}

#############################################
# KUBERNETES PROVIDER
#############################################

provider "kubernetes" {
  host                   = data.aws_eks_cluster.eks.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.eks.token
}

#############################################
# HELM PROVIDER
#############################################

provider "helm" {
  kubernetes = {
    host                   = data.aws_eks_cluster.eks.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.eks.token
  } 
}

#############################################
# ARGOCD NAMESPACE
#############################################

resource "kubernetes_namespace_v1" "argocd" {
  metadata {
    name = "argocd"
  }
}

#############################################
# ARGOCD HELM INSTALL
#############################################

resource "helm_release" "argocd" {
  name       = "argocd"
  namespace  = "argocd"

  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  set = [ {
    name  = "server.service.type"
    value = "LoadBalancer"
  }]
  depends_on = [
    kubernetes_namespace_v1.argocd
  ]
}

