# ─────────────────────────────────────────────────────────────────
# Dev EKS — Terragrunt Config
# Inherits: S3 backend + provider from root terragrunt.hcl
# Module:   modules/eks
# Depends on: networking (VPC/subnets) + iam (roles)
# ─────────────────────────────────────────────────────────────────
include "root" {
  path = find_in_parent_folders("root.hcl")
}

# ── Dependency: Networking outputs ────────────────────────────────
dependency "networking" {
  config_path = "../networking"

  # Mock outputs used during plan when networking state doesn't exist
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
  mock_outputs = {
    vpc_id             = "vpc-00000000000000000"
    private_subnet_ids = ["subnet-00000000000000001", "subnet-00000000000000002"]
  }
}

# ── Dependency: IAM outputs ───────────────────────────────────────
dependency "iam" {
  config_path = "../iam"

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
  mock_outputs = {
    cluster_role_arn = "arn:aws:iam::344626518012:role/mock-cluster-role"
    node_role_arn    = "arn:aws:iam::344626518012:role/mock-node-role"
  }
}

terraform {
  source = "../../../modules/eks"
}

inputs = {
  cluster_name       = "eks-dev"
  environment        = "dev"
  kubernetes_version = "1.31"
  aws_region         = "ap-southeast-2"
  account_id         = "344626518012"

  # From networking dependency
  vpc_id             = dependency.networking.outputs.vpc_id
  private_subnet_ids = dependency.networking.outputs.private_subnet_ids

  # From IAM dependency
  cluster_role_arn = dependency.iam.outputs.cluster_role_arn
  node_role_arn    = dependency.iam.outputs.node_role_arn

  # Node group sizing — dev uses smaller instances
  instance_types = ["t3.medium"]
  desired_size   = 2
  min_size       = 1
  max_size       = 4
}