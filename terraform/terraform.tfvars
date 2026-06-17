# ── Dev Environment Variables ─────────────────────────────────────
aws_region           = "ap-southeast-2"
cluster_name         = "eks-irsa-demo"
environment          = "dev"
vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
availability_zones   = ["ap-southeast-2a", "ap-southeast-2b"]
kubernetes_version   = "1.31"
instance_types       = ["t3.medium"]
desired_size         = 2
min_size             = 1
max_size             = 4
