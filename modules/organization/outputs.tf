output "organization_id" {
  value = aws_organizations_organization.this.id
}

output "root_id" {
  value = aws_organizations_organization.this.roots[0].id
}

output "organization_arn" {
  value = aws_organizations_organization.this.arn
}

output "ou_ids" {
  description = "All OU ids by name (top-level and child)."
  value = merge(
    { for k, ou in aws_organizations_organizational_unit.top : ou.name => ou.id },
    { for k, ou in aws_organizations_organizational_unit.child : k => ou.id },
  )
}
