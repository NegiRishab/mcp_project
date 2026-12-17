# Terraform infrastructure

This is one Terraform root with **local state only**. Run commands from the repository root with `terraform -chdir=terraform`. There is no S3 backend, remote state, DynamoDB lock table, or bootstrap bucket.

## Resources in this root

- One VPC across two Availability Zones.
- Two public subnets and two private subnets.
- Internet Gateway and one NAT Gateway.
- Internet-facing Application Load Balancer.
- Two private application EC2 instances, each running the existing frontend, backend, and chat images.
- One private EC2 instance running MongoDB and Redis, with a dedicated encrypted EBS data volume for MongoDB.
- One private, single-AZ Amazon RDS PostgreSQL instance.
- Security groups, EC2 IAM role, Systems Manager access, and CloudWatch Agent IAM permissions.

The two-AZ/four-subnet layout is needed for the ALB and RDS subnet group. This is a compact monitoring lab, not an autoscaling or highly available database design.

## Important deployment behavior

- User data installs Docker/Compose and starts the existing images from Docker Hub.
- The first application host runs the one-shot PostgreSQL migration before starting the application containers.
- Both application hosts use the same MongoDB and Redis host so load-balanced requests share application data and Pub/Sub.
- MongoDB data is stored on a separately attached EBS volume.
- EC2 instances are private and administered through Systems Manager; there is no inbound SSH rule.
- CloudWatch Agent permissions are attached now. Agent installation/configuration and dashboards are Phase 2 work.

## Local state and secrets

- Terraform state is stored locally in `terraform/terraform.tfstate`.
- Terraform-generated database, MongoDB, Redis, and JWT credentials are stored in that state and in EC2 user data. Treat the state as sensitive.
- The root `.gitignore` excludes state, plans, local provider data, and runtime environment files.
- Never commit `terraform.tfstate`, `terraform.tfstate.backup`, `terraform.tfvars`, or runtime `.env` files.
- Back up local state securely before destructive changes.

## Validate and plan

From the repository root:

```bash
git pull origin main
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
aws sts get-caller-identity --profile stack-of-dreams
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform init
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform fmt -check
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform validate
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform plan
```

Before planning, set `allowed_http_cidrs` in the untracked `terraform.tfvars` to the intended client CIDR. Review the account, region, cost-bearing resources, and full plan. Do not apply until the plan has been checked and explicitly approved.
