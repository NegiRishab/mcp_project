# DevSync AI operations agent

Python/Boto3 performs bounded, read-only AWS diagnostics. Amazon Bedrock Converse API uses tool calling to request those diagnostics and produces a structured incident investigation. The model never receives AWS credentials and cannot execute infrastructure mutations.

## Requirements

- Python 3.11+
- AWS CLI profile with read-only access to the lab diagnostics
- Amazon Bedrock model access enabled in ap-southeast-2
- A model supporting Converse and tool use (default: Amazon Nova Lite)

## Install

```bash
cd ai-agent
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
pip install -e ".[dev]"
pytest
```

## Configure and run

```bash
export AWS_PROFILE=stack-of-dreams
export AWS_REGION=ap-southeast-2
export RESOURCE_NAME_PREFIX=devsync-aiops-lab
export BEDROCK_MODEL_ID=apac.amazon.nova-lite-v1:0

devsync-aiops "Investigate current alarms and identify unhealthy DevSync components"
devsync-aiops "Investigate high CPU on the application tier" --output incident-report.json
```

The default resource prefix matches Terraform project_name and environment defaults. If either changes, set RESOURCE_NAME_PREFIX to the resulting resource prefix.

The first live run requires AWS read permissions for EC2, CloudWatch, ELBv2 and RDS, plus bedrock:InvokeModel for the selected model. See ../docs/iam-permissions.md. Enable model access in the selected region before running.

## Available read-only tools

- list_lab_instances
- get_instance_health
- get_ec2_metrics (1–6 hour window)
- list_active_alarms
- get_load_balancer_target_health
- get_rds_health
- get_rds_metrics (1–6 hour window)

Resources are discovered using the configured Name-tag prefix. Diagnostics do not start, stop, reboot, terminate, reconfigure, or modify AWS resources. Tool names are allowlisted, inputs are validated, and the tool-call loop is bounded.

## Event-driven investigation

Terraform also deploys a Lambda handler for the automated path. When a DevSync CloudWatch alarm enters ALARM, EventBridge invokes the handler; it runs the same read-only diagnostic tools, calls Bedrock, and publishes the structured report to the project's SNS topic. Set notification_email in terraform/terraform.tfvars to create an email subscription, then confirm the SNS subscription email after deployment. The Lambda path is informational only and has no remediation permissions.

## Limits and known gaps

- The first version does not query application logs. Container logs must be reviewed for secrets and configured with redaction and retention before AI analysis.
- EC2 CPU/network metrics and AWS status checks are queried. Memory and root-disk utilization are retrieved from the DevSync/Host custom namespace when the CloudWatch Agent has published them.
- Bedrock output is requested as JSON; malformed model output is returned as an unstructured fallback.
- Unit tests use fake clients and do not call AWS or Bedrock.

## Cost and safety

Bedrock inference is billed by input/output tokens. CloudWatch custom metrics, log ingestion/storage, and alarms may incur charges. Keep investigations focused, use short retention, and review costs before deployment. Never put AWS keys in source code or committed environment files.
