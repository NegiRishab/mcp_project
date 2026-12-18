# Bedrock investigation foundation

## Goal and architecture

Build a read-only AI-assisted incident investigation workflow for the DevSync AWS lab. CloudWatch collects operational signals. Python/Boto3 retrieves bounded evidence. Amazon Bedrock Converse API uses the APAC Nova Lite inference profile and tool calling to request approved diagnostics and generates a structured report. Cross-Region inference can route processing to other APAC Regions; review data-residency requirements.

Bedrock does not receive AWS credentials. The local Python process owns the AWS session, validates tool names and arguments, calls Boto3, and returns only the required evidence to the model.

## Implemented components

- CloudWatch Agent configuration for Linux CPU, memory, disk, disk I/O, TCP states, swap, and selected host logs.
- Python diagnostics for EC2 inventory/status/metrics, active CloudWatch alarms, ALB target health, and RDS status.
- Bedrock Converse agent with a strict read-only tool allowlist and bounded tool rounds.
- CLI to run an investigation and optionally save a JSON report.
- EventBridge-triggered Lambda handler that investigates CloudWatch ALARM events and publishes reports to SNS.
- Unit tests using fake clients; tests do not require live AWS or Bedrock.

## Local development

See ../ai-agent/README.md for installation and CLI usage. Unit tests do not require AWS credentials.

## Operational boundaries

- Discover resources using the configured resource-name prefix; do not hardcode instance IDs, endpoints, or IP addresses.
- EC2 metric windows are limited to 1–6 hours. Tool counts and output sizes are bounded.
- The first version does not query raw application logs or perform remediation. The Lambda notification path is informational only.
- The CloudWatch Agent configuration targets Amazon Linux 2023 and collects host logs only. Container log paths and redaction must be validated after redeployment.
- Read-only investigation only: no start/stop/reboot/terminate, security-group edits, database writes, Terraform apply/destroy, or other mutation tools.
- Treat model tool requests as untrusted input. Tool names are allowlisted and every argument is validated in application code.
- Keep credentials in a local profile or instance role. Never commit credentials, Terraform state, private keys, or runtime environment files.

## Deployment sequence requiring operator action

1. Review the Terraform plan and expected costs of NAT Gateway, EC2, RDS, ALB, EBS, CloudWatch, and Bedrock.
2. Explicitly approve infrastructure creation before applying Terraform.
3. Confirm CloudWatch Agent installation and metric/log streams on every instance.
4. Enable the selected Bedrock model in ap-southeast-2 and attach the narrowly scoped policy in ../docs/iam-permissions.md.
5. Run a read-only investigation, validate evidence, then simulate controlled incidents.
6. SNS notifications are implemented as an informational path. Any future remediation must be a separate workflow with explicit human approval.

## Definition of done

The software can discover lab resources, retrieve bounded AWS evidence, use Bedrock tool calling to request diagnostics, and return a structured incident report. End-to-end validation requires a live lab, AWS permissions, and enabled Bedrock model access. This repository change does not provision or modify live resources.
