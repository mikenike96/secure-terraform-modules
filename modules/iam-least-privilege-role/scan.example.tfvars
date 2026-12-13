role_name              = "example-reader"
trusted_principal_arns = ["arn:aws:iam::111122223333:root"]
allowed_actions        = ["s3:GetObject", "s3:ListBucket"]
resource_arns          = ["arn:aws:s3:::example-bucket", "arn:aws:s3:::example-bucket/*"]
