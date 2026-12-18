# Terraform infrastructure

The root module composes four focused child modules:

- networking: VPC, public/private subnets, internet gateway, NAT gateway and route tables.
- security: ALB/application/data/RDS security groups, EC2 IAM role and instance profile.
- database: MongoDB/Redis EC2 host, encrypted MongoDB EBS volume and private PostgreSQL RDS.
- compute: internet-facing ALB, target group/listener and two private application EC2 instances.

## Application deployment is intentionally manual

Application EC2 user data only installs and enables Docker, installs the Docker Compose v2 plugin, and prepares `/opt/devsync`. It does not copy application files, create an `.env`, pull images, run migrations, or start containers.

After Terraform provisioning, connect to each private application instance using AWS Systems Manager Session Manager (no inbound SSH is required). Copy the Compose file and your private `.env` into `/opt/devsync`. The Compose file also requires the RDS CA bundle at `/opt/devsync/certs/global-bundle.pem`. Review the migration service and run the migration once from one application host before starting the application services.

The database EC2 instance continues to bootstrap MongoDB and Redis automatically through its separate user-data template.

## State and secrets

This root uses local Terraform state. Database-generated credentials are still stored in Terraform state. Do not commit tfstate, tfvars, plans, or runtime environment files. Keep the application `.env` file only on the instances (with restrictive permissions) or in an approved secrets store. Back up state securely before destructive changes.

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
