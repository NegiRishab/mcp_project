# Terraform infrastructure

This project uses **one Terraform root with local state**. Run Terraform from this directory (or use `terraform -chdir=terraform`). Do not configure an S3 backend, remote state, DynamoDB lock table, or a bootstrap bucket.

## Target infrastructure

- One VPC spanning two Availability Zones.
- Two public subnets for the internet-facing ALB and one NAT Gateway.
- Two private subnets for the application and databases.
- One Internet Gateway and one NAT Gateway.
- One Application Load Balancer with a target group containing two application EC2 instances.
- One separate MongoDB EC2 instance with persistent EBS storage.
- One private Amazon RDS PostgreSQL instance.
- IAM instance roles and Systems Manager access.
- Security groups enforcing ALB-to-app, app-to-database, and admin/monitoring access boundaries.

The two-AZ/four-subnet layout is intentional: an Application Load Balancer requires subnets in at least two Availability Zones, and RDS subnet groups are designed to span at least two AZs. This is a compact learning environment, not a multi-AZ database or autoscaling build.

## Local state safety

- Terraform state remains in the local `terraform/terraform.tfstate` file.
- The repository `.gitignore` must exclude `*.tfstate`, `*.tfstate.*`, `.terraform/`, and sensitive variable files.
- Never commit state files or runtime secrets.
- Back up local state securely before destructive changes or moving the project to another machine.

## Workflow

From the repository root:

```bash
aws sts get-caller-identity --profile stack-of-dreams
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform init
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform fmt -check
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform validate
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform plan
```

Review the account, region, and complete plan before applying. Do not run `apply` until the plan has been reviewed and explicitly approved.
