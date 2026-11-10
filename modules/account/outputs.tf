output "account_ids" {
  description = "Account name => account id."
  value       = { for name, a in aws_organizations_account.this : name => a.id }
}
