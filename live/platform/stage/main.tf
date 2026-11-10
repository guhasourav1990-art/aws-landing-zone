# Platform account for ONE environment. It owns what every product in this environment shares:
# the VPC (shared to product accounts with RAM), the Terraform state bucket, and later the
# container registry and the GitOps hub. Only the inputs below differ between dev, stage and prod.

terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.60"
    }
  }
}

locals {
  environment = "stage"

  # Placeholders. Replace with real values from the management stack outputs.
  platform_account_id = "222222222222"
  vpc_cidr            = "10.32.0.0/20"
  azs                 = ["us-east-1a", "us-east-1b", "us-east-1c"]

  # stage: see nat_gateway_mode (dev single, stage single, prod per-az).
  nat_gateway_mode = "single"
}

provider "aws" {
  region = var.region

  # Pipelines assume a role in the platform account, never use static keys.
  assume_role {
    role_arn = "arn:aws:iam::${local.platform_account_id}:role/TerraformPipeline"
  }

  default_tags {
    tags = {
      managed-by  = "terraform"
      repo        = "aws-landing-zone"
      environment = local.environment
      stack       = "platform"
    }
  }
}

module "network" {
  source = "../../../modules/shared-vpc"

  name       = "platform-${local.environment}"
  cidr_block = local.vpc_cidr

  # /24 per zone for workloads (private), /28 per zone for load balancers and NAT (public).
  private_subnets = {
    for i, az in local.azs : "az${i + 1}" => { az = az, cidr = cidrsubnet(local.vpc_cidr, 4, i) }
  }
  public_subnets = {
    for i, az in local.azs : "az${i + 1}" => { az = az, cidr = cidrsubnet(local.vpc_cidr, 8, 200 + i) }
  }
  nat_gateway_mode = local.nat_gateway_mode

  # Share with the OU, so a newly vended product account gets subnet access by being placed in it.
  share_with = { products = var.products_ou_arn }

  flow_log_bucket_arn = var.flow_log_bucket_arn
}

module "state" {
  source = "../../../modules/state-backend"

  name               = "platform-${local.environment}"
  bucket_name        = "acme-${local.environment}-tfstate-${local.platform_account_id}"
  organization_id    = var.organization_id
  pipeline_role_arns = var.pipeline_role_arns
}
