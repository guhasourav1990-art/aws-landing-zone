terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.60"
    }
  }
}

# Account vending: one entry in accounts.yaml becomes one member account in the right OU.
resource "aws_organizations_account" "this" {
  for_each = var.accounts

  name      = each.key
  email     = each.value.email
  parent_id = var.ou_ids[each.value.ou]

  # Role the management account uses to bootstrap the new account.
  role_name = "OrganizationAccountAccessRole"

  # Never let a plan close an account by accident. Closing is a deliberate, manual act.
  close_on_deletion = false

  tags = merge(var.default_tags, {
    environment = each.value.environment
    purpose     = each.value.purpose
    owner       = each.value.owner
  })

  lifecycle {
    # role_name and iam_user_access_to_billing can only be set at creation.
    ignore_changes = [role_name, iam_user_access_to_billing]
  }
}
