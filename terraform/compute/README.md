# Compute

The single Terraform root creates two private application EC2 instances and one private data EC2 instance.

Each application EC2 runs the existing frontend, backend, and chat images with Docker Compose. Both instances point to the shared MongoDB/Redis host and the same RDS PostgreSQL database. The ALB target group distributes requests across the two application instances.

The data EC2 runs MongoDB and Redis. MongoDB's `/data/db` path is backed by a separately attached encrypted EBS volume. No application source code is changed and no images are rebuilt.

Instances use Amazon Linux 2023, Systems Manager, and user-data bootstrapping. Inspect cloud-init logs and Docker Compose logs through SSM if a target does not become healthy.
