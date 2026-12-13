# Trust policy: who may assume the role, optionally only with MFA.
data "aws_iam_policy_document" "assume_role" {
  statement {
    sid     = "AssumeRoleFromTrustedPrincipals"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = var.trusted_principal_arns
    }

    dynamic "condition" {
      for_each = var.require_mfa ? [1] : []

      content {
        test     = "Bool"
        variable = "aws:MultiFactorAuthPresent"
        values   = ["true"]
      }
    }
  }
}

resource "aws_iam_role" "this" {
  name                 = var.role_name
  assume_role_policy   = data.aws_iam_policy_document.assume_role.json
  max_session_duration = var.max_session_duration
  permissions_boundary = var.permissions_boundary_arn
  tags                 = var.tags
}

# Permissions: exactly the given actions on exactly the given resources.
data "aws_iam_policy_document" "permissions" {
  statement {
    sid       = "LeastPrivilegeAccess"
    effect    = "Allow"
    actions   = var.allowed_actions
    resources = var.resource_arns
  }
}

resource "aws_iam_role_policy" "this" {
  name   = "${var.role_name}-permissions"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.permissions.json
}
