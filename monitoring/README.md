# CloudWatch monitoring foundation

## Objective

Collect host and AWS service telemetry for DevSync without modifying application source code or rebuilding its existing images.

## Implemented configuration

- CloudWatch Agent JSON: cloudwatch-agent/amazon-cloudwatch-agent.json.
- Terraform app and data EC2 user-data installs and starts the agent.
- The EC2 role attaches AmazonSSMManagedInstanceCore and CloudWatchAgentServerPolicy.
- Host metrics are published every 60 seconds in the DevSync/Host namespace.
- Selected Amazon Linux host logs are sent to three log groups with 14-day retention.
- Terraform monitoring module provisions eight metric alarms, one CloudWatch dashboard, an EventBridge alarm-state rule, a read-only Bedrock investigation Lambda, and an encrypted SNS topic when applied. An optional email subscription is created when notification_email is set.

## Collected host signals

- CPU: idle, user, system and I/O wait.
- Memory used percentage.
- Root filesystem used percentage and free inodes.
- Disk read/write bytes and I/O time.
- TCP established and time-wait connections.
- Swap used percentage.
- Host logs: /var/log/messages, /var/log/secure and /var/log/cloud-init-output.log.

## AWS-managed metrics

- EC2: CPUUtilization and StatusCheckFailed.
- ALB: RequestCount, TargetResponseTime, HTTPCode_Target_5XX_Count, HealthyHostCount and UnHealthyHostCount.
- RDS: CPUUtilization, FreeableMemory, FreeStorageSpace and DatabaseConnections.

## Terraform alarms and dashboard

The Terraform module creates:
- Per application instance: CPU and EC2 status-check alarms (four alarms for two instances).
- ALB unhealthy target and target-generated 5xx alarms.
- RDS CPU and low-free-storage alarms.
- One dashboard with ALB, application CPU/memory/disk, and RDS widgets.

Thresholds are lab starting points, not production SLOs. The alarms do not send notifications or trigger remediation. Review alarm/dashboard charges and tune thresholds after observing normal lab traffic before applying.

## Event-driven AI investigation and notification

When any DevSync alarm enters ALARM, EventBridge invokes the Lambda investigator. The function gathers current read-only AWS evidence, calls the APAC Nova Lite inference profile through Bedrock Converse tool use, and publishes a structured report to the SNS topic. If notification_email is configured, SNS sends an email after the recipient confirms the subscription.

- The Lambda has read-only EC2, CloudWatch, ELBv2 and RDS permissions, Bedrock invocation permission, and SNS publish permission.
- Lambda reserved concurrency is limited to one invocation at a time.
- No remediation tools are exposed. Notifications are informational; an operator decides what to do.
- Cross-Region inference can process prompt/evidence in other APAC Regions. Review data-residency requirements before enabling this workflow.

## Application container logs — intentionally deferred

Do not enable Docker container log collection until the rebuilt hosts are available. First inspect Docker's logging driver, rotation, and actual log paths; inspect representative output for secrets and personal data; and decide whether redaction is required. Never collect .env files, environment variables, private keys, or arbitrary configuration directories.

## Validation after approved deployment

1. Confirm the CloudWatch Agent service is active on both application instances and the data instance.
2. Check agent logs for configuration or permission errors.
3. Confirm DevSync/Host metrics arrive with the expected InstanceId dimension.
4. Confirm the three host log groups receive streams and enforce 14-day retention.
5. Confirm all eight alarms, dashboard, EventBridge rule, Lambda function and SNS topic are created.
6. Generate controlled CPU/memory/disk events and verify metric behavior.
7. Review CloudWatch ingestion, storage, custom metric, alarm and dashboard costs.

No AWS resources are created by committing these files. Terraform deployment requires a separately reviewed and approved plan.
