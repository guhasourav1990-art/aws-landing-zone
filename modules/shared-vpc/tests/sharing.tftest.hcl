# Behaviour tests with a mocked cloud: no account needed.
mock_provider "aws" {}

variables {
  name       = "platform-test"
  cidr_block = "10.16.0.0/20"
  private_subnets = {
    az1 = { az = "us-east-1a", cidr = "10.16.0.0/24" }
    az2 = { az = "us-east-1b", cidr = "10.16.1.0/24" }
    az3 = { az = "us-east-1c", cidr = "10.16.2.0/24" }
  }
  public_subnets = {
    az1 = { az = "us-east-1a", cidr = "10.16.8.0/28" }
    az2 = { az = "us-east-1b", cidr = "10.16.8.16/28" }
    az3 = { az = "us-east-1c", cidr = "10.16.8.32/28" }
  }
  share_with = { products = "arn:aws:organizations::999999999999:ou/o-exampleorg1/ou-ex00-products1" }
}

run "only_private_subnets_are_shared" {
  command = plan

  assert {
    condition     = length(aws_ram_resource_association.subnets) == 3
    error_message = "Exactly the three private subnets should be shared, never the public ones."
  }

  assert {
    condition     = length(aws_ram_principal_association.subnets) == 1
    error_message = "One principal (the products OU) should receive the share."
  }

  assert {
    condition     = aws_ram_resource_share.subnets.allow_external_principals == false
    error_message = "Sharing must stay inside the organization."
  }
}

run "single_nat_mode_creates_one_gateway" {
  command = plan
  variables {
    nat_gateway_mode = "single"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 1
    error_message = "single mode should create exactly one NAT gateway."
  }
}

run "per_az_nat_mode_creates_one_per_zone" {
  command = plan
  variables {
    nat_gateway_mode = "per-az"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 3
    error_message = "per-az mode should create one NAT gateway per zone."
  }
}

run "none_mode_creates_no_gateway_and_no_default_route" {
  command = plan
  variables {
    nat_gateway_mode = "none"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0 && length(aws_route.private_nat) == 0
    error_message = "none mode must have no NAT gateway and no private default route."
  }
}

run "rejects_unknown_nat_mode" {
  command = plan
  variables {
    nat_gateway_mode = "everywhere"
  }
  expect_failures = [var.nat_gateway_mode]
}
