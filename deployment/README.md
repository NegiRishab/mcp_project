# Application deployment

This directory contains deployment-time configuration for the existing DevSync images. Application source and image tags are unchanged.

- `docker-compose.yml`: frontend, backend, chat, and one-shot PostgreSQL migration service. It expects external RDS, MongoDB, and Redis URLs.
- `database-compose.yml`: MongoDB and Redis services for the separate data EC2 instance. MongoDB stores data at `/data/mongodb`.
- `.env.example`: placeholder reference only. Terraform user data writes runtime environment files on EC2; never commit real values.
- `certs/`: the app hosts download the Amazon RDS CA bundle during bootstrap.

Both application EC2 instances share the same MongoDB and Redis host. This is important for meaningful load-balancer tests and shared chat/Pub/Sub behavior. PostgreSQL is Amazon RDS, not a Compose service.

The first app instance runs the migration profile once during bootstrap. The other app instance does not run migrations.
