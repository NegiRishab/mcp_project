# Terraform infrastructure

The root module composes four focused child modules:

- networking: VPC, public/private subnets, internet gateway, NAT gateway and route tables.
- security: ALB/application/data/RDS security groups, EC2 IAM role and instance profile.
- database: MongoDB/Redis EC2 host, encrypted MongoDB EBS volume and private PostgreSQL RDS.
- compute: internet-facing ALB, target group/listener and two private application EC2 instances.
- monitoring: CloudWatch alarms/dashboard, EventBridge alarm routing, Bedrock investigation Lambda and SNS notifications.

## EC2 bootstrap behavior

Application EC2 user data:
- Installs Docker and the Docker Compose v2 plugin.
- Installs and starts the CloudWatch Agent using the configuration in monitoring/cloudwatch-agent.
- Prepares /opt/devsync for the operator's manual deployment through SSM.
- Does not copy application files, create the application .env, pull DevSync images, run migrations, or start application containers.

Database EC2 user data:
- Installs Docker, Docker Compose v2 and the CloudWatch Agent.
- Configures host telemetry and selected Linux host logs.
- Mounts the encrypted MongoDB EBS volume.
- Downloads the database Compose file and starts MongoDB and Redis.

The EC2 instance profile attaches AmazonSSMManagedInstanceCore and CloudWatchAgentServerPolicy. No static AWS keys are installed on EC2.

## Application deployment is intentionally manual

After Terraform provisioning, connect to each private application instance using AWS Systems Manager Session Manager (no inbound SSH is required). Copy the Compose file and your private .env into /opt/devsync. The Compose file also requires the RDS CA bundle at /opt/devsync/certs/global-bundle.pem. Review the migration service and run the migration once from one application host before starting the application services.

The application source code and published images remain unchanged.

## State, secrets and costs

This root uses local Terraform state. Database-generated credentials are stored in Terraform state. Do not commit tfstate, tfvars, plans, or runtime environment files. Keep application .env only on the instances with restrictive permissions or in an approved secrets store. Back up state securely before destructive changes.

The lab can incur ongoing charges from NAT Gateway, EC2, ALB, RDS, EBS, CloudWatch custom metrics/log ingestion/alarms/dashboard, Lambda, SNS, and Bedrock model inference. Stop/destroy resources when not in use, but preserve any data you need first. Review the estimate and plan before applying.

## Validate and plan

Run from the repository root:

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform init
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform fmt -recursive
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform validate
AWS_PROFILE=stack-of-dreams terraform -chdir=terraform plan
```

Restrict allowed_http_cidrs to a trusted public IP /32. Review account, region, resource changes and costs before applying. If notification_email is configured, confirm the SNS email subscription after apply. Do not apply until the plan has been reviewed and explicitly approved.
