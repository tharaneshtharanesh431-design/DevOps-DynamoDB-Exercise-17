# ─────────────────────────────────────────────────────────────────
# Dev IAM — Terragrunt Config
# Inherits: S3 backend + provider from root terragrunt.hcl
# Module:   modules/iam
# No dependencies: IAM roles are standalone resources
# ─────────────────────────────────────────────────────────────────
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/iam"
}

inputs = {
  cluster_name = "eks-dev"
  environment  = "dev"
}