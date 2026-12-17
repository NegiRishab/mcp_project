# Terraform bootstrap

This root creates the private S3 bucket used by the project's other Terraform roots.

## Security and state design

- Bucket name is derived from the authenticated AWS account ID and configured region.
- S3 versioning is enabled to recover prior state versions.
- Server-side encryption and all public-access blocks are enabled.
- Bucket ownership is enforced.
- Terraform's native S3 lockfile is used by downstream roots (`use_lockfile = true`); no DynamoDB lock table is required.
- `prevent_destroy` protects the state bucket from accidental Terraform deletion.

## Bootstrap procedure

1. Authenticate with the intended AWS profile and verify the AWS account ID.
2. Copy `terraform.tfvars.example` to `terraform.tfvars` only if changing the default region.
3. Run `terraform init`, `terraform fmt -check`, `terraform validate`, and `terraform plan`.
4. Review the plan carefully, then apply only after confirming the AWS account and globally unique bucket name.
5. Keep this bootstrap root's initial state in a protected local location or migrate it to the created bucket after verifying the bucket exists. Never commit state files.
6. Configure downstream Terraform roots with the bucket output and a distinct state key per root.

## Local commands

From the repository root:

```bash
aws sts get-caller-identity --profile stack-of-dreams
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform/bootstrap init
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform/bootstrap fmt -check
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform/bootstrap validate
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform/bootstrap plan
```

The account returned by STS must be the intended project account. Do not apply if the account, region, or plan is unexpected.

No AWS resources are created by this repository edit. An apply must be run and approved separately.
