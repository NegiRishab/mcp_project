# Application deployment

This directory contains deployment-time configuration for the existing DevSync images. Application source and image tags are unchanged.

- `docker-compose.yml`: frontend, backend, chat, and one-shot PostgreSQL migration service. It expects external RDS, MongoDB, and Redis URLs.
- `database-compose.yml`: MongoDB and Redis services for the separate data EC2 instance. MongoDB stores data at `/data/mongodb`.
- `.env.example`: placeholder reference only. Terraform database user data creates the database host runtime environment file; the application host `.env` is prepared manually. Never commit real values.
- `certs/`: create this directory on each application host and download the current Amazon RDS CA bundle as `global-bundle.pem` before running the migration or backend.

Both application EC2 instances share the same MongoDB and Redis host. This is important for meaningful load-balancer tests and shared chat/Pub/Sub behavior. PostgreSQL is Amazon RDS, not a Compose service.

Application EC2 user data does not run migrations or start application containers. After infrastructure provisioning, the operator prepares the application Compose file, runtime `.env`, and RDS CA bundle through SSM. Run the migration profile exactly once from one application host, then start the application services on both hosts.
