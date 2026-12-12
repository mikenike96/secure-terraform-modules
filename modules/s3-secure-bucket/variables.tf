variable "bucket_name" {
  description = "Globally unique name of the S3 bucket."
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN for encryption. If null, S3-managed keys (AES256) are used."
  type        = string
  default     = null
}

variable "access_log_bucket" {
  description = "Optional name of the bucket that receives S3 access logs. If null, access logging is disabled."
  type        = string
  default     = null
}
