# Security module

Owns the ALB, application, data, and RDS security groups plus the EC2 IAM role and instance profile.

- HTTP/80 is allowed to the ALB only from root variable `allowed_http_cidrs`.
- App port 8080 is reachable only from the ALB security group.
- MongoDB/27017, Redis/6379, and PostgreSQL/5432 are reachable only from the application security group.
- EC2 uses Systems Manager; no inbound SSH rule is created.
- The instance role includes Systems Manager and CloudWatch Agent managed policies.
