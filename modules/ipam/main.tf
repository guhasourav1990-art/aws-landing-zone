terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.60"
    }
  }
}

# One IPAM, one top pool, one pool per environment. Nobody picks a CIDR by hand again.
resource "aws_vpc_ipam" "this" {
  description = "${var.name} address plan"

  dynamic "operating_regions" {
    for_each = toset(var.operating_regions)
    content {
      region_name = operating_regions.value
    }
  }

  tags = var.tags
}

resource "aws_vpc_ipam_pool" "top" {
  description    = "Top pool: the organization's whole private range"
  address_family = "ipv4"
  ipam_scope_id  = aws_vpc_ipam.this.private_default_scope_id
  locale         = null
  tags           = var.tags
}

resource "aws_vpc_ipam_pool_cidr" "top" {
  ipam_pool_id = aws_vpc_ipam_pool.top.id
  cidr         = var.top_cidr
}

# Regional pools are what VPCs allocate from. A pool needs a locale to be usable by a VPC.
resource "aws_vpc_ipam_pool" "env" {
  for_each = var.environment_cidrs

  description         = "${each.key} pool in ${var.home_region}"
  address_family      = "ipv4"
  ipam_scope_id       = aws_vpc_ipam.this.private_default_scope_id
  source_ipam_pool_id = aws_vpc_ipam_pool.top.id
  locale              = var.home_region

  # VPCs get a /20 unless the request says otherwise; nothing smaller than /24.
  allocation_default_netmask_length = 20
  allocation_min_netmask_length     = 24
  allocation_max_netmask_length     = 16

  tags = merge(var.tags, { environment = each.key })

  depends_on = [aws_vpc_ipam_pool_cidr.top]
}

resource "aws_vpc_ipam_pool_cidr" "env" {
  for_each = var.environment_cidrs

  ipam_pool_id = aws_vpc_ipam_pool.env[each.key].id
  cidr         = each.value
}

# Share each environment pool with that environment's platform account only.
resource "aws_ram_resource_share" "env" {
  for_each = var.environment_cidrs

  name                      = "${var.name}-ipam-${each.key}"
  allow_external_principals = false
  tags                      = var.tags
}

resource "aws_ram_resource_association" "env" {
  for_each = var.environment_cidrs

  resource_arn       = aws_vpc_ipam_pool.env[each.key].arn
  resource_share_arn = aws_ram_resource_share.env[each.key].arn
}

resource "aws_ram_principal_association" "env" {
  for_each = var.share_with

  principal          = each.value
  resource_share_arn = aws_ram_resource_share.env[each.key].arn
}
