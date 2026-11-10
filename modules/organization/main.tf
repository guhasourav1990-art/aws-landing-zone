terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.60"
    }
  }
}

# The organization is the root of every account. Run this once, from the management account.
resource "aws_organizations_organization" "this" {
  feature_set = "ALL"

  # Services that may act across accounts. Enable only what the platform uses.
  aws_service_access_principals = var.service_access_principals
  enabled_policy_types          = ["SERVICE_CONTROL_POLICY", "TAG_POLICY"]
}

# Two levels of OUs are enough for most organizations. Deeper trees make SCP inheritance hard to reason about.
resource "aws_organizations_organizational_unit" "top" {
  for_each  = var.top_level_ous
  name      = each.value
  parent_id = aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_organizational_unit" "child" {
  for_each  = var.child_ous
  name      = each.key
  parent_id = aws_organizations_organizational_unit.top[each.value].id
}

# Lets RAM share resources (subnets, IPAM pools) to the whole organization or to an OU.
resource "aws_ram_sharing_with_organization" "this" {
  count      = var.enable_ram_sharing ? 1 : 0
  depends_on = [aws_organizations_organization.this]
}
