# ─────────────────────────────────────────────────────────────────
# Prod IAM — Terragrunt Config
# ─────────────────────────────────────────────────────────────────
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/iam"
}

inputs = {
  cluster_name = "eks-prod"
  environment  = "prod"
}