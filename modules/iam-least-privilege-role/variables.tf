variable "role_name" {
  description = "Name of the IAM role."
  type        = string
}

variable "trusted_principal_arns" {
  description = "ARNs of the accounts, roles or users that may assume this role. Wildcards are not allowed."
  type        = list(string)

  validation {
    condition     = length(var.trusted_principal_arns) > 0
    error_message = "At least one trusted principal must be given."
  }

  validation {
    condition     = alltrue([for p in var.trusted_principal_arns : !strcontains(p, "*")])
    error_message = "Wildcards are not allowed in trusted principals."
  }
}

variable "allowed_actions" {
  description = "IAM actions the role may perform. Wildcards are not allowed."
  type        = list(string)

  validation {
    condition     = length(var.allowed_actions) > 0
    error_message = "At least one action must be given."
  }

  validation {
    condition     = alltrue([for a in var.allowed_actions : !strcontains(a, "*")])
    error_message = "Wildcards are not allowed in actions (least privilege)."
  }
}

variable "resource_arns" {
  description = "ARNs the actions apply to. Wildcards are not allowed."
  type        = list(string)

  validation {
    condition     = length(var.resource_arns) > 0
    error_message = "At least one resource ARN must be given."
  }

  validation {
    condition     = alltrue([for r in var.resource_arns : startswith(r, "arn:") && r != "*" && !endswith(r, ":*")])
    error_message = "Resource ARNs must start with arn: and must not be catch-all ARNs (a bare * or an ARN ending in :*). Wildcards inside a resource path such as bucket/* are allowed."
  }
}

variable "require_mfa" {
  description = "Require multi-factor authentication when assuming the role."
  type        = bool
  default     = true
}

variable "max_session_duration" {
  description = "Maximum session duration in seconds (3600 to 14400)."
  type        = number
  default     = 3600

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 14400
    error_message = "max_session_duration must be between 3600 and 14400 seconds."
  }
}

variable "permissions_boundary_arn" {
  description = "Optional ARN of a permissions boundary policy."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
