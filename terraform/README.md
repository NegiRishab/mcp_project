# Terraform infrastructure

Terraform is the source of truth for AWS infrastructure. Keep reusable infrastructure code here; do not place application source code in this directory.

Planned modules/directories:
- `bootstrap/`: remote Terraform state bucket and state-locking configuration.
- `networking/`: VPC, public/private subnets, routes, and NAT design.
- `security/`: IAM roles and security groups.
- `compute/`: EC2 application host and instance profile.
- `database/`: Amazon RDS for PostgreSQL and subnet group.

Phase 1 will implement and validate these foundations incrementally. Do not apply resources until the plan has been reviewed.
