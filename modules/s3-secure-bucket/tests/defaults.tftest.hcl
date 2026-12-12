# Simulated AWS provider: no account or credentials needed.
mock_provider "aws" {}

variables {
  bucket_name = "example-secure-bucket-for-tests"
}

run "public_access_is_fully_blocked" {
  command = plan

  assert {
    condition = (
      aws_s3_bucket_public_access_block.this.block_public_acls == true &&
      aws_s3_bucket_public_access_block.this.block_public_policy == true &&
      aws_s3_bucket_public_access_block.this.ignore_public_acls == true &&
      aws_s3_bucket_public_access_block.this.restrict_public_buckets == true
    )
    error_message = "All four public access block settings must be enabled."
  }
}

run "versioning_is_enabled" {
  command = plan

  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "Bucket versioning must be enabled."
  }
}

run "uses_s3_managed_encryption_by_default" {
  command = plan

  assert {
    condition     = [for r in aws_s3_bucket_server_side_encryption_configuration.this.rule : r.apply_server_side_encryption_by_default[0].sse_algorithm] == ["AES256"]
    error_message = "Without a KMS key, the bucket must use AES256 encryption."
  }
}

run "uses_kms_when_key_is_given" {
  command = plan

  variables {
    kms_key_arn = "arn:aws:kms:eu-central-1:111122223333:key/11111111-2222-3333-4444-555555555555"
  }

  assert {
    condition     = [for r in aws_s3_bucket_server_side_encryption_configuration.this.rule : r.apply_server_side_encryption_by_default[0].sse_algorithm] == ["aws:kms"]
    error_message = "With a KMS key, the bucket must use aws:kms encryption."
  }
}

run "logging_is_off_without_target" {
  command = plan

  assert {
    condition     = length(aws_s3_bucket_logging.this) == 0
    error_message = "No logging resource should exist without access_log_bucket."
  }
}

run "logging_is_on_with_target" {
  command = plan

  variables {
    access_log_bucket = "example-log-bucket"
  }

  assert {
    condition     = length(aws_s3_bucket_logging.this) == 1
    error_message = "A logging resource must exist when access_log_bucket is set."
  }
}
