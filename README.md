# AI-Powered DevOps Monitoring with Amazon Bedrock

Build an AI-assisted operations and incident-investigation platform around the existing DevSync application. DevSync is the workload used to generate realistic operational signals; the engineering focus is CloudWatch, Python/Boto3 diagnostics, and Amazon Bedrock. Application source code and published container images remain unchanged.

## Existing application

- Frontend (Nginx)
- Main backend (NestJS)
- Chat (WebSocket service)
- Redis (cache and Pub/Sub)
- MongoDB (chat data)
- Amazon RDS for PostgreSQL (main relational database)

The existing Docker Compose deployment runs the application containers and a one-shot migration service. PostgreSQL is provisioned separately as RDS.

## Target AWS architecture

- One VPC across two Availability Zones.
- Public subnets for the internet-facing Application Load Balancer and NAT Gateway.
- Private subnets for application and database workloads.
- Two EC2 application instances behind an Application Load Balancer.
- One separate EC2 instance for MongoDB and Redis, with persistent EBS storage for MongoDB.
- Amazon RDS for PostgreSQL in private subnets.
- Systems Manager for instance administration; no public SSH requirement.
- Amazon CloudWatch for infrastructure, container, and application telemetry.
- A Python diagnostic service using Boto3 to retrieve bounded, read-only AWS evidence.
- An Amazon Bedrock-powered investigation workflow that analyzes that evidence and produces incident reports.

This is intentionally a small test environment. The infrastructure exists to provide a realistic workload for monitoring and AI incident-analysis experiments.

## Main learning outcomes

1. Understand CloudWatch metrics, logs, alarms, dashboards, and log-based detection.
2. Build reliable Python/Boto3 diagnostic functions for EC2, CloudWatch, ALB, and application logs.
3. Build an AI investigation agent using Amazon Bedrock tool use and structured evidence.
4. Test realistic scenarios: high CPU, memory pressure, container failure, HTTP 5xx, unhealthy ALB targets, database connectivity failures, and uneven traffic distribution.
5. Generate evidence-based incident reports and later add notifications and approval-gated remediation.
6. Recreate the AWS lab and deploy the unchanged DevSync workload when the software integration is ready.

## Repository layout

```text
mcp_project/
├── terraform/       # Terraform infrastructure
├── deployment/      # Existing Docker Compose and runtime configuration template
├── monitoring/      # CloudWatch Agent, logs, alarms, dashboards
├── ai-agent/        # Python diagnostics and Bedrock investigation workflow
└── docs/            # Architecture and operational scenarios
```

## Delivery phases

- [ ] Phase 1 — Monitoring foundation: define telemetry, CloudWatch metrics, logs, dashboards, and alarms.
- [ ] Phase 2 — Python diagnostics: implement safe, bounded Boto3 functions for EC2, CloudWatch, ALB, and logs.
- [ ] Phase 3 — Bedrock investigation agent: connect model tool use to the diagnostic functions and produce evidence-based analysis.
- [ ] Phase 4 — Incident reporting: standardize severity, evidence, probable cause, confidence, and recommended next checks.
- [ ] Phase 5 — Recreate the AWS lab, deploy DevSync, and run end-to-end incident simulations.
- [ ] Phase 6 — Notifications and carefully approval-gated remediation experiments.

## Engineering guardrails

- Do not modify DevSync application source code or rebuild its existing images.
- Keep local Terraform state, passwords, tokens, private keys, and runtime environment files out of Git.
- Use least-privilege IAM, private database networking, encryption, and Systems Manager.
- Start with read-only monitoring and investigation. AI-driven infrastructure changes require explicit safeguards and human approval.
- Review every Terraform plan before applying. No infrastructure should be applied or destroyed without the user's approval.
- Discover AWS resources through stable tags and configuration rather than hardcoding transient IDs or IP addresses.

## Current status

The initial infrastructure lab was provisioned and inspected, but infrastructure work is intentionally paused while the software workflow is built. The MongoDB/Redis EC2 bootstrap was found without the Docker CLI; troubleshooting is deferred until the lab is recreated.

The current development focus is CloudWatch monitoring, Python/Boto3 diagnostics, and direct Amazon Bedrock integration. No MCP server or MCP client is part of the project architecture.

See [docs/bedrock-agent-foundation.md](docs/bedrock-agent-foundation.md) for the replacement design and implementation sequence.
