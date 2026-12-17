# AI-Powered DevOps Monitoring with MCP

Build an infrastructure and AI-assisted operations layer around the existing DevSync application. The application source code and published container images remain unchanged.

## Existing application components

- Frontend (Nginx)
- Main backend (NestJS)
- Chat (WebSocket service)
- Redis (cache and Pub/Sub)
- MongoDB (chat data)
- Amazon RDS for PostgreSQL (main relational database; external to Docker Compose)

The Compose deployment runs the five container services and a one-shot migration service. PostgreSQL is provisioned separately as RDS.

## Project outcomes

1. Deploy the existing application on AWS EC2 using Terraform and Docker Compose.
2. Provision a private Amazon RDS PostgreSQL database and connect it securely to the application.
3. Collect host, container, and application telemetry using Amazon CloudWatch.
4. Build a Python MCP server exposing validated, read-oriented diagnostic tools.
5. Integrate Amazon Bedrock to investigate alerts, correlate metrics/logs, and produce evidence-based incident reports.
6. Add notifications and later evaluate approval-gated remediation.

## Repository layout

```text
mcp_project/
├── terraform/
│   ├── bootstrap/
│   ├── networking/
│   ├── security/
│   ├── compute/
│   └── database/
├── deployment/
│   ├── docker-compose.yml
│   ├── .env.example
│   ├── certs/
│   └── scripts/
├── monitoring/
│   ├── cloudwatch-agent/
│   ├── alarms/
│   ├── dashboards/
│   └── log-config/
├── mcp-server/
├── ai-agent/
└── docs/
```

## Delivery phases

- [ ] Phase 1 — AWS foundation and application deployment: Terraform state bootstrap scaffolded; next implement VPC/networking, IAM/security groups, EC2, RDS PostgreSQL, Docker Compose deployment, migrations, and application validation.
- [ ] Phase 2 — CloudWatch: host/container/application logs, metrics, dashboards, and alarms.
- [ ] Phase 3 — MCP server: controlled diagnostic tools and tests.
- [ ] Phase 4 — Bedrock investigation agent: evidence-based incident analysis.
- [ ] Phase 5 — Alert-triggered investigations and incident notifications.
- [ ] Phase 6 — Safe remediation evaluation with explicit approval gates.

## Engineering guardrails

- Do not modify DevSync application source code or rebuild its existing images.
- Keep Terraform state, passwords, tokens, private keys, and runtime `.env` files out of Git.
- Use least-privilege IAM, private database networking, encryption, and Systems Manager rather than public SSH where practical.
- Start with read-only monitoring and investigation. AI-driven infrastructure changes require explicit safeguards and approval.
- Prefer incremental, reviewed Terraform plans and document operational decisions.

## Current status

Repository scaffolding and deployment-file organization are underway. AWS resources will be added in reviewed increments; no infrastructure has been applied by this repository setup step.
