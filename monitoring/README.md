# Monitoring foundation

## Objective

Collect enough host, container, application, and AWS service telemetry to investigate DevSync incidents without changing the DevSync application source or rebuilding its images.

## Phase 1 scope

1. EC2 host metrics through the CloudWatch Agent: CPU, memory, disk, disk I/O, network, and swap.
2. Host logs: Linux system logs and CloudWatch Agent operational logs.
3. Container logs: Docker stdout/stderr logs, enabled only after confirming the Docker logging driver and reviewing logs for accidental secrets.
4. AWS-managed metrics: EC2 basic monitoring, ALB request/latency/target-health metrics, and RDS metrics.
5. CloudWatch alarms and a dashboard for the most useful operational signals.

## Configuration

- `cloudwatch-agent/amazon-cloudwatch-agent.json` is the initial Linux agent configuration.
- Log groups use the `/devsync/` prefix. Apply retention policies when the log groups are provisioned.
- The agent requires an EC2 instance role with the CloudWatch Agent permissions; do not store AWS keys on instances.
- Keep log collection narrow. Never collect `.env` files, application configuration, credentials, or arbitrary filesystem content.

## Validation before deployment

- Confirm the Linux distribution and actual log paths on the rebuilt EC2 instances.
- Confirm Docker's logging driver and log file rotation settings before enabling container log collection.
- Confirm instance role permissions and log-group retention.
- Review estimated CloudWatch ingestion, storage, custom metric, and alarm costs before enabling collection.
- No AWS resources are created by committing these configuration files. Deployment requires a separately reviewed and approved Terraform change.
