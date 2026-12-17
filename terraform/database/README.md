# Database

The single Terraform root creates:

- A private, single-AZ Amazon RDS PostgreSQL instance. Its subnet group contains private subnets in two AZs.
- A separate private EC2 instance running MongoDB and Redis.
- An encrypted EBS data volume mounted at `/data/mongodb` for MongoDB persistence.

Both app instances connect to the same RDS, MongoDB, and Redis endpoints. Security groups permit database traffic only from the application security group.

Terraform generates database credentials and places them in local state and instance user data. Protect local state as sensitive data. The initial lab intentionally has no database failover or multi-AZ database configuration.
