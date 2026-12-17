# Security

Security groups and the EC2 instance profile are defined in the single Terraform root.

- ALB accepts HTTP on port 80 from `allowed_http_cidrs`.
- Application instances accept port 8080 only from the ALB security group.
- MongoDB (27017) and Redis (6379) accept traffic only from the application security group.
- RDS PostgreSQL (5432) accepts traffic only from the application security group.
- EC2 instances have no inbound SSH rule and use Systems Manager.
- EC2 role has Systems Manager and CloudWatch Agent managed policies.

The lab currently uses HTTP rather than HTTPS because no domain/ACM certificate was supplied. Do not expose database ports publicly.
