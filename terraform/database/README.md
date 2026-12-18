# Database module

Owns the private MongoDB/Redis EC2 host, its encrypted persistent MongoDB EBS volume, and private single-AZ PostgreSQL RDS.

The module generates MongoDB, Redis, JWT, and PostgreSQL credentials and exports sensitive values for the compute module. These values are persisted in local Terraform state and instance user data; protect both.
