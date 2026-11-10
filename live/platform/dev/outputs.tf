output "vpc_id" {
  value = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "Product accounts use these ids. They appear in each product account once RAM shares the subnets."
  value       = module.network.private_subnet_ids
}

output "state_backend_snippet" {
  value = module.state.backend_snippet
}
