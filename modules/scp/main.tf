terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.60"
    }
  }
}

# One service control policy plus its attachments. SCPs never grant access; they only set the ceiling.
resource "aws_organizations_policy" "this" {
  name        = var.name
  description = var.description
  type        = "SERVICE_CONTROL_POLICY"
  content     = var.policy_json
}

resource "aws_organizations_policy_attachment" "this" {
  for_each  = var.targets
  policy_id = aws_organizations_policy.this.id
  target_id = each.value
}
