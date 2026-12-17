# Networking

Networking resources are defined in the single root at `../main.tf`.

- One VPC: `10.50.0.0/16`.
- Two public subnets across two AZs for the internet-facing ALB and one NAT Gateway.
- Two private subnets across two AZs for the application EC2 instances and private databases.
- Internet Gateway for public subnet ingress/egress.
- One NAT Gateway for outbound access from private EC2 instances (Docker Hub image pulls and Systems Manager connectivity).
- Public and private route tables.

One NAT Gateway is intentionally used to limit the lab's infrastructure footprint; it is not a highly available egress design.
