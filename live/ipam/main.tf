# IPAM lives in the prod platform account (delegated administrator for the organization).
# It owns the address plan so no team picks a CIDR by hand.

terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.60"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      managed-by = "terraform"
      repo       = "aws-landing-zone"
      stack      = "ipam"
    }
  }
}

module "ipam" {
  source = "../../modules/ipam"

  name              = "acme"
  home_region       = "us-east-1"
  operating_regions = ["us-east-1", "us-west-2"]

  # Ranges are examples. Real plans reserve room for growth, a disaster-recovery region and acquisitions.
  top_cidr = "10.0.0.0/8"
  environment_cidrs = {
    dev   = "10.16.0.0/12"
    stage = "10.32.0.0/12"
    prod  = "10.48.0.0/12"
  }

  # Environment => platform account id, filled in once the accounts exist.
  share_with = {}
}

output "environment_pool_ids" {
  value = module.ipam.environment_pool_ids
}
