# ─────────────────────────────────────────────────────────────────
# Root Terragrunt Configuration (root.hcl)
# Provides: S3 remote state backend + provider generation for all
# child modules under live/dev and live/prod.
# ─────────────────────────────────────────────────────────────────

locals {
  account_id = "344626518012"
  region     = "ap-southeast-2"
}

# ── Remote State ─────────────────────────────────────────────────
remote_state {
  backend = "s3"

  config = {
    bucket       = "eks-platform-tfstate-${local.account_id}"
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = local.region
    encrypt      = true
    use_lockfile = true
  }

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }
}

# ── Provider Generation ───────────────────────────────────────────
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite"
  contents  = <<-PROVIDER
    terraform {
      required_version = ">= 1.5"

      required_providers {
        aws = {
          source  = "hashicorp/aws"
          version = "~> 5.0"
        }
        tls = {
          source  = "hashicorp/tls"
          version = "~> 4.0"
        }
      }
    }

    provider "aws" {
      region = "ap-southeast-2"
    }
  PROVIDER
}

# ── Common Inputs ─────────────────────────────────────────────────
inputs = {
  aws_region = local.region
  account_id = local.account_id
}