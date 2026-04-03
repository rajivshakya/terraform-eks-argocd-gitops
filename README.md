This is the complete explantion
# 🚀 EKS + ArgoCD Deployment using Terraform

This project provisions a complete **AWS EKS (Elastic Kubernetes Service)** cluster along with **ArgoCD (GitOps tool)** using a modular Terraform architecture.

It uses **Terraform workspaces** to support multi-environment deployments such as dev, stage, and prod.

---

## 📌 Architecture Overview

* Custom **VPC** with public & private subnets
* Internet Gateway & NAT Gateway
* IAM roles for EKS cluster & node group
* EKS Cluster (Kubernetes v1.29)
* Managed Node Group (EC2 instances)
* Bastion Host (Ubuntu)
* ArgoCD deployed via Helm
* ArgoCD exposed via AWS LoadBalancer

---

## 🗂️ Project Structure

```
eks-argocd-terraform/
│
├── modules/
│   ├── vpc/
│   ├── iam/
│   ├── eks/
│   ├── bastion/
│   └── argocd/
│
├── providers/
├── scripts/
│
├── terraform.tfvars
├── variables.tf
├── main.tf
│
└── terraform.tfstate.d/
    ├── dev/
    ├── stage/
    └── prod/
```

---

## 🌍 Multi-Environment Support

```bash
terraform workspace list
```

---

## ⚙️ Prerequisites

* AWS Account
* IAM User with required permissions
* Terraform installed
* AWS CLI installed
* kubectl installed

---

## 🔐 AWS Configuration

```bash
aws configure
```

---

## 🚀 Deployment Steps

### ⚠️ Important: Two-Phase Deployment

This project requires **two Terraform apply steps** due to dependency between EKS and ArgoCD.

---

### 🔹 Phase 1: Deploy Infrastructure (EKS)

Before running the first apply, **comment out the ArgoCD module** in `main.tf`:

```hcl
# module "argocd" {
#   source = "./modules/argocd"
#   cluster_name = module.eks.cluster_name
#   region       = var.region
# }
```

Now run:

```bash
terraform init
terraform workspace select stage
terraform apply
```

---

### 🔹 Phase 2: Deploy ArgoCD

After EKS cluster and node group are ready:

1. Uncomment the ArgoCD module:

```hcl
module "argocd" {
  source = "./modules/argocd"
  cluster_name = module.eks.cluster_name
  region       = var.region
}
```

2. Run Terraform again:

```bash
terraform apply
```

---

### 🧠 Why Two Phases?

ArgoCD module uses:

* Kubernetes provider
* Helm provider

These require an **already running EKS cluster**.

If ArgoCD is deployed in the same apply:

* Terraform tries to access the cluster before it exists ❌
* This results in errors

👉 Therefore:

* First apply → create EKS
* Second apply → install ArgoCD

---

## ☸️ Configure kubectl

```bash
aws eks update-kubeconfig --region ap-south-1 --name eks-argocd-stage
```

---

## 🔍 Verify Cluster

```bash
kubectl get nodes
```

---

## 🚀 ArgoCD Access

```bash
kubectl get svc -n argocd
```

Open in browser:

```
https://<EXTERNAL-IP>
```

---

### 🔑 Default Login

* Username: `admin`

```bash
kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath="{.data.password}" | base64 -d
```

---

## 📊 Verification Commands

```bash
kubectl get pods -n kube-system
kubectl get pods -n argocd
kubectl get svc -n argocd
```

---

## 🧠 Key Features

* Modular Terraform architecture
* Workspace-based environment separation
* Private subnet worker nodes
* Bastion host access
* ArgoCD via Helm
* LoadBalancer exposure
* GitOps-ready setup

---

## ⚠️ Notes

* LoadBalancer used for demo
* For production:

  * Use ALB Ingress
  * Configure domain + SSL
  * Restrict access

---

## 🚀 Future Enhancements

* ALB Ingress + domain
* HTTPS (ACM)
* GitHub integration
* CI/CD pipeline
* Monitoring stack

---

## 🙌 Conclusion

End-to-end DevOps workflow:

* Terraform → Infra
* EKS → Kubernetes
* ArgoCD → GitOps

---

💡 Production-ready foundation 🚀

## 🧨 Destroy Process (Important)

Due to dependencies between EKS and ArgoCD, infrastructure **cannot be destroyed in a single step**.

### ❗ Problem

ArgoCD module uses Kubernetes and Helm providers, which require a running EKS cluster.

During destroy:

* Terraform tries to delete EKS first
* ArgoCD still attempts to connect to the cluster
* This results in errors

---

### ✅ Solution: Two-Phase Destroy

---

### 🔹 Step 1: Remove ArgoCD

Comment out the ArgoCD module in `main.tf`:

```hcl
# module "argocd" {
#   source = "./modules/argocd"
#   cluster_name = module.eks.cluster_name
#   region       = var.region
# }
```

Then run:

```bash
terraform apply
```

This will remove all ArgoCD resources.

---

### 🔹 Step 2: Destroy Remaining Infrastructure

Now run:

```bash
terraform destroy
```

---

### 🧠 Summary

| Step | Action                |
| ---- | --------------------- |
| 1    | Remove ArgoCD (apply) |
| 2    | Destroy EKS + Infra   |

---

### 💡 Best Practice

Always destroy dependent components **before** destroying the base infrastructure.

---

⚠️ Skipping this process may result in Terraform errors.
