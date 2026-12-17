# AI-Powered DevOps Monitoring with MCP

Build an AI-assisted operations and incident-investigation platform around the existing DevSync application. DevSync is the workload used to generate realistic operational signals; the primary engineering focus is CloudWatch, MCP, the AI agent, and Amazon Bedrock. Application source code and published container images remain unchanged.

## Existing application

- Frontend (Nginx)
- Main backend (NestJS)
- Chat (WebSocket service)
- Redis (cache and Pub/Sub)
- MongoDB (chat data)
- Amazon RDS for PostgreSQL (main relational database)

The existing Docker Compose deployment runs the application containers and a one-shot migration service. PostgreSQL is provisioned separately as RDS.

## Target AWS architecture

- One VPC across two Availability Zones (the ALB and RDS subnet-group requirements make a single-AZ design unsuitable).
- Four subnets: two public subnets for the internet-facing Application Load Balancer and one NAT Gateway; two private subnets for application and database workloads.
- Two EC2 application instances behind an Application Load Balancer, so we can generate traffic and observe load distribution and instance-level behavior.
- One separate EC2 instance for MongoDB and Redis, with persistent EBS storage for MongoDB.
- Amazon RDS for PostgreSQL in private subnets.
- Internet Gateway and one NAT Gateway.
- Systems Manager for instance administration; no public SSH requirement.
- Amazon CloudWatch for infrastructure, container, and application telemetry.

This is intentionally a small test environment. We are not building an autoscaling platform or a highly available database cluster. The infrastructure exists to provide a realistic workload for monitoring and AI incident-analysis experiments.

## Main learning outcomes

1. Deploy the existing DevSync images without changing application source.
2. Understand CloudWatch metrics, logs, alarms, dashboards, and log-based detection.
3. Build a Python MCP server exposing safe, read-only diagnostic tools.
4. Build an AI agent using Amazon Bedrock that investigates monitoring signals, correlates evidence, and produces incident reports.
5. Test realistic scenarios: high CPU, memory pressure, container failure, HTTP 5xx, unhealthy ALB targets, database connectivity failures, and uneven traffic distribution.
6. Later evaluate notifications and approval-gated remediation.

## Repository layout

```text
mcp_project/
├── terraform/       # One Terraform root; local state only
├── deployment/      # Existing Docker Compose and runtime configuration template
├── monitoring/      # CloudWatch Agent, logs, alarms, dashboards
├── mcp-server/      # Read-only diagnostic MCP tools
├── ai-agent/        # Bedrock-powered investigation agent
└── docs/            # Architecture and operational scenarios
```

## Delivery phases

- [ ] Phase 1 — Minimal AWS infrastructure and DevSync deployment.
- [ ] Phase 2 — CloudWatch: host/container/application metrics, logs, dashboards, and alarms.
- [ ] Phase 3 — MCP server: diagnostic tools and tests.
- [ ] Phase 4 — Bedrock investigation agent: evidence-based incident analysis.
- [ ] Phase 5 — End-to-end incident simulations and report generation.
- [ ] Phase 6 — Notifications and carefully approval-gated remediation experiments.

## Engineering guardrails

- Do not modify DevSync application source code or rebuild its existing images.
- Use local Terraform state in the project directory. Do not configure an S3 backend or create a Terraform state bucket for this project.
- Keep local state files, passwords, tokens, private keys, and runtime `.env` files out of Git.
- Use least-privilege IAM, private database networking, encryption, and Systems Manager.
- Start with read-only monitoring and investigation. AI-driven infrastructure changes require explicit safeguards and approval.
- Review every Terraform plan before applying. No infrastructure should be applied without the user's approval.

## Current status

The local-state Terraform infrastructure and split application/data Compose definitions have been added to the repository. They have not yet been validated on the user's machine or applied; no AWS resources have been created by these repository edits.
