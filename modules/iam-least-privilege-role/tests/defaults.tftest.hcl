mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  role_name              = "example-readonly-role"
  trusted_principal_arns = ["arn:aws:iam::111122223333:root"]
  allowed_actions        = ["s3:GetObject"]
  resource_arns          = ["arn:aws:s3:::example-bucket/*"]
}

run "session_is_short_by_default" {
  command = plan

  assert {
    condition     = aws_iam_role.this.max_session_duration == 3600
    error_message = "Default session duration must be 3600 seconds."
  }
}

run "mfa_condition_exists_by_default" {
  command = plan

  assert {
    condition     = [for s in data.aws_iam_policy_document.assume_role.statement : length(s.condition)] == [1]
    error_message = "The trust policy must contain exactly one condition (MFA) by default."
  }
}

run "mfa_condition_can_be_turned_off" {
  command = plan

  variables {
    require_mfa = false
  }

  assert {
    condition     = [for s in data.aws_iam_policy_document.assume_role.statement : length(s.condition)] == [0]
    error_message = "Without require_mfa, the trust policy must have no condition."
  }
}

run "rejects_wildcard_action" {
  command = plan

  variables {
    allowed_actions = ["s3:*"]
  }

  expect_failures = [var.allowed_actions]
}

run "rejects_wildcard_principal" {
  command = plan

  variables {
    trusted_principal_arns = ["*"]
  }

  expect_failures = [var.trusted_principal_arns]
}

run "rejects_catch_all_resource" {
  command = plan

  variables {
    resource_arns = ["*"]
  }

  expect_failures = [var.resource_arns]
}

run "rejects_all_buckets_resource" {
  command = plan

  variables {
    resource_arns = ["arn:aws:s3:::*"]
  }

  expect_failures = [var.resource_arns]
}

run "rejects_too_long_session" {
  command = plan

  variables {
    max_session_duration = 43200
  }

  expect_failures = [var.max_session_duration]
}
