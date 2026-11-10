terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.60"
    }
  }

  # Remote state is created by a one-time bootstrap (docs/bootstrap-order.md), then enabled here:
  # backend "s3" {
  #   bucket       = "acme-mgmt-tfstate-111111111111"
  #   key          = "management/terraform.tfstate"
  #   region       = "us-east-1"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}

provider "aws" {
  region = var.home_region

  default_tags {
    tags = {
      managed-by = "terraform"
      repo       = "aws-landing-zone"
      stack      = "management"
    }
  }
}

locals {
  accounts = yamldecode(file("${path.module}/accounts.yaml"))

  # Platform accounts are the only ones allowed to create network resources.
  # Account ids are placeholders until the accounts exist.
}

module "organization" {
  source = "../../modules/organization"
}

module "accounts" {
  source = "../../modules/account"

  accounts = local.accounts
  ou_ids   = module.organization.ou_ids
}

# ---- Guardrails (service control policies) -------------------------------------------------
# Principle: few, simple, explainable. Each one has a decision record in docs/scp-catalogue.md.

locals {
  scp_deny_leave_org = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "DenyLeaveOrganization"
      Effect   = "Deny"
      Action   = ["organizations:LeaveOrganization"]
      Resource = "*"
    }]
  })

  scp_deny_root_user = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "DenyRootUserActions"
      Effect   = "Deny"
      Action   = "*"
      Resource = "*"
      Condition = {
        StringLike = { "aws:PrincipalArn" = "arn:aws:iam::*:root" }
      }
    }]
  })

  scp_region_restriction = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "DenyOutsideApprovedRegions"
      Effect = "Deny"
      # Global services are exempted, otherwise IAM and similar break.
      NotAction = [
        "iam:*", "organizations:*", "route53:*", "route53domains:*", "cloudfront:*",
        "waf:*", "wafv2:*", "support:*", "budgets:*", "ce:*", "sts:*", "account:*",
      ]
      Resource = "*"
      Condition = {
        StringNotEquals = { "aws:RequestedRegion" = var.approved_regions }
      }
    }]
  })

  scp_protect_audit = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "DenyDisablingAuditAndDetection"
      Effect = "Deny"
      Action = [
        "cloudtrail:StopLogging", "cloudtrail:DeleteTrail", "cloudtrail:UpdateTrail",
        "config:StopConfigurationRecorder", "config:DeleteConfigurationRecorder",
        "guardduty:DeleteDetector", "guardduty:DisassociateFromMasterAccount",
      ]
      Resource = "*"
      Condition = {
        # Break-glass: the security account's role can still change these.
        StringNotLike = { "aws:PrincipalArn" = "arn:aws:iam::*:role/SecurityBreakGlass" }
      }
    }]
  })

  scp_no_public_buckets = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "DenyDisablingAccountPublicAccessBlock"
      Effect   = "Deny"
      Action   = ["s3:PutAccountPublicAccessBlock"]
      Resource = "*"
    }]
  })

  scp_workloads_no_network_changes = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "ProductAccountsCannotCreateNetworks"
      Effect = "Deny"
      Action = [
        "ec2:CreateVpc", "ec2:CreateInternetGateway", "ec2:CreateNatGateway",
        "ec2:CreateVpcPeeringConnection", "ec2:CreateTransitGateway",
        "ec2:AttachInternetGateway", "ec2:CreateVpnGateway",
      ]
      Resource = "*"
    }]
  })
}

module "scp_deny_leave_org" {
  source      = "../../modules/scp"
  name        = "deny-leave-organization"
  description = "Accounts cannot leave the organization."
  policy_json = local.scp_deny_leave_org
  targets     = { root = module.organization.root_id }
}

module "scp_deny_root_user" {
  source      = "../../modules/scp"
  name        = "deny-root-user"
  description = "The root user of member accounts cannot act. Humans use SSO roles."
  policy_json = local.scp_deny_root_user
  targets = {
    infrastructure = module.organization.ou_ids["Infrastructure"]
    workloads      = module.organization.ou_ids["Workloads"]
  }
}

module "scp_region_restriction" {
  source      = "../../modules/scp"
  name        = "region-restriction"
  description = "Only approved regions may be used."
  policy_json = local.scp_region_restriction
  targets     = { root = module.organization.root_id }
}

module "scp_protect_audit" {
  source      = "../../modules/scp"
  name        = "protect-audit-and-detection"
  description = "Audit and detection services cannot be switched off."
  policy_json = local.scp_protect_audit
  targets     = { root = module.organization.root_id }
}

module "scp_no_public_buckets" {
  source      = "../../modules/scp"
  name        = "keep-s3-public-access-block"
  description = "The account-level S3 public access block cannot be removed."
  policy_json = local.scp_no_public_buckets
  targets     = { root = module.organization.root_id }
}

module "scp_workloads_no_network_changes" {
  source      = "../../modules/scp"
  name        = "workloads-use-shared-network"
  description = "Product accounts use the shared VPC; they cannot create their own networks."
  policy_json = local.scp_workloads_no_network_changes
  targets     = { workloads = module.organization.ou_ids["Workloads"] }
}
