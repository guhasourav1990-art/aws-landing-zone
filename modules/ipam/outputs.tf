output "environment_pool_ids" {
  description = "Environment => IPAM pool id."
  value       = { for k, p in aws_vpc_ipam_pool.env : k => p.id }
}
