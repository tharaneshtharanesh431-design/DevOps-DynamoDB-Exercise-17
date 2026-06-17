# ─────────────────────────────────────────────────────────────────
# Prod Networking — Terragrunt Config
# Uses 10.1.0.0/16 (non-overlapping with dev 10.0.0.0/16)
# so VPC peering is possible in the future.
# ─────────────────────────────────────────────────────────────────
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/networking"
}

inputs = {
  cluster_name         = "eks-prod"
  environment          = "prod"
  vpc_cidr             = "10.1.0.0/16"
  public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
  private_subnet_cidrs = ["10.1.11.0/24", "10.1.12.0/24"]
  availability_zones   = ["ap-southeast-2a", "ap-southeast-2b"]
}