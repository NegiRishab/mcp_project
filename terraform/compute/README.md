# Compute module

Owns the internet-facing ALB, HTTP listener, target group, and two private application EC2 instances.

Application user data installs and enables Docker, installs the Docker Compose v2 CLI plugin, and prepares `/opt/devsync` for the operator. It does not download Compose files, create environment files, pull images, run migrations, or start application containers.

Deploy the application manually through AWS Systems Manager Session Manager after infrastructure provisioning. Keep the real `.env` file out of Git and Terraform. The Compose definition also expects the RDS CA bundle at `./certs/global-bundle.pem`; place that file in the deployment directory before starting the migration or backend containers.

The database module retains its independent user-data bootstrap for MongoDB and Redis.
