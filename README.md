# AI-Powered DevOps Monitoring with MCP

A hands-on DevOps and AI project that deploys the existing DevSync application on AWS EC2, then builds an MCP-based monitoring and incident-investigation system around it.

## Project goals

1. Deploy the existing DevSync application on AWS EC2 using Terraform and Docker Compose.
2. Collect host, container, and application telemetry with Amazon CloudWatch.
3. Build a Python MCP server that exposes controlled, read-oriented AWS and host diagnostic tools.
4. Integrate an AI agent with Amazon Bedrock to investigate alerts, correlate metrics and logs, and produce evidence-based incident reports.
5. Add notifications and, only after safe validation, tightly controlled remediation workflows.

## Planned architecture

- **Application:** Existing DevSync frontend, backend, and chat services/container images.
- **Infrastructure:** AWS VPC and EC2 provisioned with Terraform.
- **Runtime:** Docker Compose.
- **Observability:** CloudWatch metrics, logs, alarms, and CloudWatch Agent.
- **Secure operations:** IAM least privilege and AWS Systems Manager (SSM); avoid inbound SSH where practical.
- **MCP server:** Python MCP SDK with explicit, validated tool inputs.
- **AI:** Amazon Bedrock.
- **Notifications:** Amazon SNS (or another explicitly selected notification channel).

## Delivery phases

- [ ] Phase 1 — Inspect the existing DevSync deployment requirements and deploy it on EC2.
- [ ] Phase 2 — Configure CloudWatch metrics, logs, dashboards, and alarms.
- [ ] Phase 3 — Implement the MCP server and test its diagnostic tools.
- [ ] Phase 4 — Integrate the AI investigation agent with Amazon Bedrock.
- [ ] Phase 5 — Trigger investigations from alerts and send incident reports.
- [ ] Phase 6 — Evaluate safe, approval-gated remediation.

## Engineering guardrails

- Keep this project isolated from the existing Terraform and EKS repositories.
- Reuse the existing DevSync application and images where feasible; avoid unnecessary application-code changes.
- Use Terraform for reproducible infrastructure and keep state and secrets out of Git.
- Apply least-privilege IAM, secure secret handling, and cost-aware resource choices.
- Begin with read-only monitoring and investigation. Do not allow an AI agent to make infrastructure changes without explicit safeguards and approval.
- Document architecture decisions, deployment steps, operational runbooks, and interview-level explanations.

## Repository layout (planned)

```text
mcp_project/
├── terraform/          # AWS infrastructure
├── app-deployment/     # Compose files and deployment configuration
├── monitoring/         # CloudWatch agent, dashboards, alarms
├── mcp-server/         # Python MCP server and diagnostic tools
├── ai-agent/           # Bedrock integration and investigation logic
├── docs/               # Architecture, decisions, runbooks
└── README.md
```

The layout will be refined after inspecting the current DevSync images, runtime configuration, and AWS requirements.
