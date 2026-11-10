output "organization_id" {
  value = module.organization.organization_id
}

output "ou_ids" {
  value = module.organization.ou_ids
}

output "account_ids" {
  description = "Account name => id. Feed these into the platform stacks."
  value       = module.accounts.account_ids
}
