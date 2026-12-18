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

- One VPC across two Availability Zones, with public and private subnets.
- Internet-facing ALB; two private application EC2 instances.
- Separate private EC2 instance for MongoDB and Redis, with persistent EBS storage for MongoDB.
- Private Amazon RDS PostgreSQL.
- Systems Manager for administration; no public SSH requirement.
- CloudWatch Agent for host metrics and selected Linux host logs.
- Python/Boto3 diagnostic engine with bounded, read-only AWS evidence collection.
- Amazon Bedrock Converse API with tool use for evidence-led investigation and structured incident reports.
- EventBridge-triggered Lambda investigations on CloudWatch ALARM transitions, with SNS incident notifications.

## Repository layout

```text
mcp_project/
├── terraform/       # AWS infrastructure and CloudWatch Agent bootstrap
├── deployment/      # Existing Docker Compose and runtime configuration template
├── monitoring/      # CloudWatch Agent, alarms, dashboards and log design
├── ai-agent/        # Python diagnostics and Bedrock investigation workflow
└── docs/            # Architecture, IAM and incident scenarios
```

## Delivery status

| Phase | Deliverable | Status |
|---|---|---|
| 1 | CloudWatch Agent configuration and EC2 bootstrap integration | <badge>Code prepared; deploy pending</badge> |
| 2 | Python/Boto3 read-only diagnostics and tests | <badge>Implemented; CI tests passed, local test pending</badge> |
| 3 | Bedrock Converse tool-use investigation agent | <badge>Implemented; live model test pending</badge> |
| 4 | Structured incident report and JSON output | <badge>Implemented</badge> |
| 5 | Recreate lab, deploy DevSync, validate telemetry and simulate incidents | <badge>Awaiting approval</badge> |
| 6 | EventBridge → Lambda → Bedrock → SNS incident notification | <badge>Code prepared; deploy pending</badge> |
| 7 | Human-approved remediation workflow | <badge>Future phase</badge> |

## Local quick start

Use Python 3.11+ and uv:

```bash
cd ai-agent
uv sync --extra dev
uv run pytest
uv run devsync-aiops "Investigate current alarms and unhealthy DevSync components"
```

The tests use fake AWS clients and do not require a live AWS account. The CLI's live investigation requires the IAM permissions in [docs/iam-permissions.md](docs/iam-permissions.md), the APAC Nova Lite inference profile enabled from ap-southeast-2 (review cross-Region data handling), and a running lab.

See:
- [Bedrock architecture and implementation](docs/bedrock-agent-foundation.md)
- [IAM permissions](docs/iam-permissions.md)
- [Incident scenarios](docs/incident-scenarios.md)
- [Monitoring configuration](monitoring/README.md)

## Engineering guardrails

- Do not modify DevSync application source code or rebuild its existing images.
- Keep Terraform state, passwords, tokens, private keys, and runtime environment files out of Git.
- Use least-privilege IAM, private database networking, encryption, and Systems Manager.
- The AI agent is read-only. No infrastructure mutation tools are exposed to Bedrock.
- Review every Terraform plan and AWS cost estimate. Do not apply or destroy infrastructure without explicit approval.
- Discover AWS resources through stable tags and configuration rather than hardcoding transient IDs or IP addresses.

## Current status

The first infrastructure lab was provisioned and inspected, but AWS infrastructure work is paused while the software is prepared. A previous MongoDB/Redis host bootstrap did not have Docker available; the revised user-data installs Docker and the CloudWatch Agent. This fix still requires validation on a newly approved deployment.

The project no longer contains an MCP server or client. The implementation uses direct Python/Boto3 integration with Amazon Bedrock.
