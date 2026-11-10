mock_provider "aws" {}

variables {
  ou_ids = { Products-Dev = "ou-ex00-products1" }
}

run "accepts_a_valid_account" {
  command = plan
  variables {
    accounts = {
      orders-dev = { email = "aws+orders-dev@example.com", ou = "Products-Dev", environment = "dev", purpose = "x", owner = "orders-team" }
    }
  }

  assert {
    condition     = length(aws_organizations_account.this) == 1
    error_message = "One entry should vend one account."
  }

  assert {
    condition     = aws_organizations_account.this["orders-dev"].close_on_deletion == false
    error_message = "Accounts must never be closed by a plan."
  }
}

run "rejects_unknown_environment" {
  command = plan
  variables {
    accounts = {
      orders-qa = { email = "aws+orders-qa@example.com", ou = "Products-Dev", environment = "qa", purpose = "x", owner = "orders-team" }
    }
  }
  expect_failures = [var.accounts]
}
