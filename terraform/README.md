# Terraform infrastructure

The root module composes four focused child modules:

- networking: VPC, public/private subnets, internet gateway, NAT gateway and route tables.
- security: ALB/application/data/RDS security groups, EC2 IAM role and instance profile.
- database: MongoDB/Redis EC2 host, encrypted MongoDB EBS volume and private PostgreSQL RDS.
- compute: internet-facing ALB, target group/listener and two private DevSync application EC2 instances.

The user-data templates remain in ../user_data and are consumed by the compute and database modules. Existing Docker images and Compose definitions are unchanged.

## State and secrets

This root uses local Terraform state. Generated credentials are stored in state and user-data, so treat state and plans as sensitive. Never commit tfstate, tfvars, plans, or runtime environment files. Back up state securely before destructive changes.

## Validate and plan

Run from the repository root:

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform init
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform fmt -recursive
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform validate
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform plan
```

Restrict allowed_http_cidrs to a trusted public IP /32. Review account, region, resource changes and costs before applying. Do not apply until the plan has been reviewed.
