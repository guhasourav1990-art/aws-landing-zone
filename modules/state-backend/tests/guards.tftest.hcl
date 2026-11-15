mock_provider "aws" {
  # The mock returns random text for computed values. A key policy must be valid JSON, so give it one.
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  name            = "platform-test"
  bucket_name     = "acme-test-tfstate-111111111111"
  organization_id = "o-exampleorg1"
}

run "rejects_empty_pipeline_role_list" {
  command = plan
  variables {
    pipeline_role_arns = []
  }
  expect_failures = [var.pipeline_role_arns]
}

run "state_is_versioned_and_encrypted" {
  command = plan
  variables {
    pipeline_role_arns = ["arn:aws:iam::111111111111:role/TerraformPipeline"]
  }

  assert {
    condition     = aws_s3_bucket_versioning.state.versioning_configuration[0].status == "Enabled"
    error_message = "State bucket must be versioned."
  }

  assert {
    condition     = aws_kms_key.state.enable_key_rotation == true
    error_message = "State key must rotate."
  }
}
