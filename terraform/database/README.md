# Database

Phase 1 database scope: Amazon RDS for PostgreSQL, deployed into private subnets with storage encryption and security-group access only from the application host. The application migration container will run against the RDS endpoint. Credentials must be supplied securely, not committed to Git.