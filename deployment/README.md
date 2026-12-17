# Application deployment

This directory contains deployment-time configuration for the existing DevSync container images.

- `docker-compose.yml`: existing frontend, backend, chat, Redis, MongoDB, and one-shot migration service definitions.
- `.env.example`: variable-name and placeholder reference only. Create a real `.env` on the deployment host; never commit it.
- `certs/`: deployment-host-only RDS CA bundle.

PostgreSQL is Amazon RDS and is intentionally not defined as a Compose service. No application source code or image build process belongs here.