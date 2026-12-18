# Compute module

Owns the internet-facing ALB, HTTP listener, target group, and two private application EC2 instances.

Each application host starts the existing frontend, backend, and chat Docker images from the repository Compose file. The first host runs the one-shot PostgreSQL migration. The module receives database endpoints and sensitive credentials from the database module. Application images and application source are not modified.
