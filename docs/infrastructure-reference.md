# Infrastructure reference snapshot

> **Historical reference only — captured 2026-12-18 before the planned teardown.**
>
> The exact Terraform outputs (resource IDs, private IP, ALB DNS name, and RDS endpoint) are retained in the user's local-only notes, not in this public repository. These values change after destroy/recreate and must never be hardcoded into MCP tools or application code.

## Captured deployment shape

| Output | Captured information |
|---|---|
| AWS Region | ap-southeast-2 |
| VPC | One VPC; exact ID kept locally |
| Public subnets | Two; exact IDs kept locally |
| Private subnets | Two; exact IDs kept locally |
| Application EC2 instances | Two; exact instance IDs kept locally |
| MongoDB/Redis EC2 instance | One; exact instance ID and private IP kept locally |
| Application Load Balancer | Internet-facing; exact DNS name kept locally |
| RDS PostgreSQL | Private endpoint on port 5432; exact endpoint kept locally |

## Intended topology

- One VPC across two Availability Zones.
- Public subnets host the internet-facing ALB and NAT gateway.
- Two private application EC2 instances serve DevSync behind the ALB.
- A separate private EC2 instance hosts MongoDB and Redis.
- Amazon RDS for PostgreSQL is private.
- EC2 administration uses Systems Manager Session Manager; no inbound SSH is required.

## Operational notes

- The captured MongoDB/Redis instance did not have the Docker CLI available during the first inspection. The bootstrap issue was intentionally deferred so MCP and monitoring development could proceed first.
- This public document intentionally excludes AWS resource IDs, IP addresses, DNS endpoints, credentials, passwords, tokens, and runtime environment files.
- Keep exact deployment outputs in a local-only file. Before redeployment, run Terraform plan and review it. After apply, refresh the local snapshot if useful.
- Never use historical IDs or IP addresses as MCP configuration. Discover current resources by stable tags and configuration.
