# Infrastructure reference snapshot

> **Historical reference only — captured 2026-12-18 before the planned teardown.**
>
> These values describe one deployment of the MCP lab infrastructure. Terraform destroy/recreate operations will change instance IDs, subnet IDs, VPC ID, and likely the ALB DNS name. Never hardcode these values in the MCP server, monitoring configuration, or application code. Retrieve fresh values from Terraform outputs after the next apply.

## Deployment outputs

| Output | Captured value |
|---|---|
| ALB DNS name | devsync-mcp-lab-alb-445778778.ap-southeast-2.elb.amazonaws.com |
| App instance 1 | i-048b0c716496e814e |
| App instance 2 | i-023b960f7a41ca616 |
| MongoDB/Redis instance | i-02613b7e3bbb08e42 |
| MongoDB/Redis private IP | 10.50.11.245 |
| Private subnet 1 | subnet-069675e97442bdc6e |
| Private subnet 2 | subnet-0de89ed69b527b9cd |
| Public subnet 1 | subnet-096fd7b540b05acfa |
| Public subnet 2 | subnet-03c09ab751d51e3ef |
| RDS PostgreSQL endpoint | devsync-mcp-lab-postgres.cr64a4eus814.ap-southeast-2.rds.amazonaws.com |
| RDS PostgreSQL port | 5432 |
| VPC | vpc-05ca56bc1892a032c |
| AWS Region | ap-southeast-2 |

## Intended topology

- One VPC across two Availability Zones.
- Public subnets host the internet-facing ALB and NAT gateway.
- Two private application EC2 instances serve DevSync behind the ALB.
- A separate private EC2 instance hosts MongoDB and Redis.
- Amazon RDS for PostgreSQL is private.
- EC2 administration uses Systems Manager Session Manager; no inbound SSH is required.

## Operational notes

- The captured MongoDB/Redis instance did not have the Docker CLI available during the first inspection. The bootstrap issue was intentionally deferred so MCP and monitoring development could proceed first.
- This snapshot does not include credentials, passwords, tokens, or runtime environment files. Never add those to this file.
- Before redeployment, run Terraform plan and review it. After apply, refresh this document only if a new snapshot is useful; keep secrets out of Git.
