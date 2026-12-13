# secure-terraform-modules

Small, tested Terraform modules with secure defaults and a CI quality gate.
Built as a hands-on project to practice security engineering for infrastructure as code:
secure-by-default design, automated tests, automated scanning, documented risk decisions.

## Modules

### `s3-secure-bucket`

An AWS S3 bucket that is locked down by default.

| Control | Threat it addresses |
|---|---|
| Public access block (all four settings) | Data leak through a publicly reachable bucket or a misconfigured ACL/policy |
| Ownership controls (`BucketOwnerEnforced`) | Confusing, error-prone ACL-based permissions; access is governed by IAM and bucket policies only |
| Encryption at rest (AES256, or KMS if a key is given) | Exposure of stored data; a KMS key adds key-level access control and audit |
| Versioning | Accidental deletion or overwriting of objects, including ransomware-style overwrites |
| Bucket policy denying non-HTTPS requests | Interception of data in transit |
| Optional access logging | Missing audit trail for investigations |

#### Usage

```hcl
module "bucket" {
  source = "github.com/mikenike96/secure-terraform-modules//modules/s3-secure-bucket"

  bucket_name       = "my-globally-unique-bucket-name"
  kms_key_arn       = "arn:aws:kms:eu-central-1:111122223333:key/..."  # optional
  access_log_bucket = "my-central-log-bucket"                          # optional

  tags = {
    owner = "security-team"
  }
}
```

#### Inputs

| Name | Description | Default |
|---|---|---|
| `bucket_name` | Globally unique bucket name | required |
| `kms_key_arn` | KMS key for encryption; if `null`, S3-managed keys (AES256) are used | `null` |
| `access_log_bucket` | Bucket that receives access logs; if `null`, logging is off | `null` |
| `tags` | Tags applied to all resources | `{}` |

### `iam-least-privilege-role`

An IAM role with no wildcards, MFA on assumption and short sessions. See [modules/iam-least-privilege-role/README.md](modules/iam-least-privilege-role/README.md).

## Quality gate

Every push and pull request runs the following checks (see `.github/workflows/ci.yml`):

1. `terraform fmt -check`
2. `terraform validate`
3. `terraform test` (unit tests with a mocked AWS provider, no credentials needed)
4. Trivy misconfiguration scan; any finding fails the build

Run the same checks locally from `modules/s3-secure-bucket`:

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform test
docker run --rm -v "$PWD":/src:ro aquasec/trivy:latest config --ignorefile /src/.trivyignore /src
```

The CI pipeline was verified to fail when a protection is weakened: switching off one public access
setting in a test branch turns the build red.

## Design decisions and accepted risks

- **Access logging is optional.** The module cannot decide where logs go, and the log bucket
  needs its own configuration. The related Trivy finding (AWS-0089) is suppressed in
  `.trivyignore` with a documented reason. Callers are expected to pass `access_log_bucket`.
- **Pinned scanner image.** CI runs Trivy by image digest instead of `latest`, so the pipeline
  does not silently change when an upstream tag moves.
- **Least privilege in CI.** The workflow only has read access to the repository contents.

## Limitations

- Tests run at plan level against a mocked provider. The module has not been deployed to a real
  AWS account as part of this project.
- The HTTPS-only policy is not asserted in unit tests (the mock returns placeholder policy
  JSON); it relies on the scanner and on review.
- Not covered: object lock, MFA delete, lifecycle rules, replication, IAM policy design for the
  workload, and a threat model of the application that uses the bucket.

## Ideas for next steps

- Additional modules (network baseline, least-privilege IAM role)
- Pin GitHub Actions by commit SHA
- Map controls to a standard (for example CIS benchmarks) and add a risk-tier questionnaire
