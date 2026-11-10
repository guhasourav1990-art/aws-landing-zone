output "vpc_id" {
  value = aws_vpc.this.id
}

output "private_subnet_ids" {
  description = "Key => subnet id. Product accounts reference these ids when they create workloads."
  value       = { for k, s in aws_subnet.private : k => s.id }
}

output "public_subnet_ids" {
  value = { for k, s in aws_subnet.public : k => s.id }
}

output "resource_share_arn" {
  value = aws_ram_resource_share.subnets.arn
}
