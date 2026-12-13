# iam-least-privilege-role

An IAM role that can only do what you explicitly list, and that can only be assumed by principals you explicitly name.

## Controls

| Control | Threat it addresses |
|---|---|
| No wildcards in actions | Overly broad permissions, privilege escalation |
| Resource ARNs must start with `arn:` and must not be catch-all (`*`, or an ARN ending in `:*`) | Access to every resource of a service |
| No wildcards in trusted principals | Anyone could assume the role |
| MFA required to assume the role (default on) | Stolen credentials alone are not enough |
| Session duration 1 hour by default, 4 hours maximum | Long-lived stolen session tokens |
| Optional permissions boundary | Upper limit on permissions, even if the role is later extended |

Invalid inputs are rejected when the configuration is planned, and the unit tests verify this.

## Usage

Example: read-only access to one bucket created with the `s3-secure-bucket` module.

```hcl
module "bucket" {
  source      = "../s3-secure-bucket"
  bucket_name = "my-globally-unique-bucket-name"
}

module "reader" {
  source = "../iam-least-privilege-role"

  role_name              = "reports-reader"
  trusted_principal_arns = ["arn:aws:iam::111122223333:root"]
  allowed_actions        = ["s3:GetObject", "s3:ListBucket"]

  resource_arns = [
    module.bucket.bucket_arn,
    "${module.bucket.bucket_arn}/*",
  ]
}
```

## Inputs

| Name | Description | Default |
|---|---|---|
| `role_name` | Name of the role | required |
| `trusted_principal_arns` | Who may assume the role | required |
| `allowed_actions` | Allowed IAM actions, no wildcards | required |
| `resource_arns` | Resources the actions apply to | required |
| `require_mfa` | Require MFA when assuming the role | `true` |
| `max_session_duration` | Seconds, 3600 to 14400 | `3600` |
| `permissions_boundary_arn` | Optional permissions boundary | `null` |
| `tags` | Tags for all resources | `{}` |

## Limitations

- The MFA condition fits human users. Services and other roles (for example a CI pipeline) have no MFA sign-in, so set `require_mfa = false` for them and compensate with tight trusted principals.
- Wildcards in actions are rejected completely. This is stricter than AWS requires and is a deliberate choice for this module.
- Wildcards inside a resource path (such as `bucket/*`) are allowed. The check does not catch every overly broad pattern, for example `arn:aws:s3:::prefix*`.
- Tests run at plan level against a mocked provider. The module has not been deployed to a real AWS account as part of this project.
