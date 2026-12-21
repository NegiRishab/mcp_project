# Compute module

Owns the internet-facing ALB, HTTP listener, target group, and two private application EC2 instances.

Application user data targets the x86-64 Amazon Linux 2023 AMI. It installs Docker Engine and the CloudWatch Agent, installs the pinned Docker Compose CLI plugin with checksum verification, enables Docker, configures host telemetry, and prepares `/opt/devsync` for the operator. The script uses the preinstalled `curl-minimal` package and records output in `/var/log/devsync-bootstrap.log`.

It does not download Compose files, create environment files, download the RDS CA bundle, pull images, run migrations, or start application containers.

Deploy the application manually through AWS Systems Manager Session Manager after infrastructure provisioning. Keep the real `.env` file out of Git and Terraform. The Compose definition expects the RDS CA bundle at `./certs/global-bundle.pem`; download it into the deployment directory before starting the migration or backend containers.

The database module retains its independent user-data bootstrap for MongoDB and Redis.
