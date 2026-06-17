# ─────────────────────────────────────────────────────────────────
# Prod EKS — Terragrunt Config
# Uses t3.large with 3 desired nodes for higher baseline capacity.
# ─────────────────────────────────────────────────────────────────
include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "networking" {
  config_path = "../networking"

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
  mock_outputs = {
    vpc_id             = "vpc-00000000000000000"
    private_subnet_ids = ["subnet-00000000000000001", "subnet-00000000000000002"]
  }
}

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
  cluster_name       = "eks-prod"
  environment        = "prod"
  kubernetes_version = "1.31"
  aws_region         = "ap-southeast-2"
  account_id         = "344626518012"

  vpc_id             = dependency.networking.outputs.vpc_id
  private_subnet_ids = dependency.networking.outputs.private_subnet_ids
  cluster_role_arn   = dependency.iam.outputs.cluster_role_arn
  node_role_arn      = dependency.iam.outputs.node_role_arn

  # Prod uses larger instances and higher desired count
  instance_types = ["t3.large"]
  desired_size   = 3
  min_size       = 2
  max_size       = 6
}