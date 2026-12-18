# Bedrock investigation foundation

## Goal

Build a read-only AI-assisted incident investigation workflow for the DevSync AWS lab. Python/Boto3 retrieves operational evidence from AWS; Amazon Bedrock analyzes the evidence and produces a structured incident report. There is no MCP server or MCP client in this design.

## Architecture and responsibilities

- **Telemetry** — CloudWatch Agent and AWS integrations collect host, container, application, ALB, and database signals.
- **Detection** — CloudWatch alarms and log-based metrics identify conditions that need investigation.
- **Diagnostic layer** — Python functions using Boto3 retrieve bounded, read-only evidence from EC2, CloudWatch, CloudWatch Logs, and ELBv2.
- **AI investigation** — an application invokes an Amazon Bedrock model and provides a controlled set of diagnostic tools. The application executes approved read-only tool requests and returns their results to the model.
- **Incident report** — the workflow summarizes observed facts, likely causes, confidence, impact, and recommended next checks.
- **Human operator** — reviews findings and decides what action to take. Any future remediation must be separately designed with explicit approval and least privilege.

Bedrock does not directly gain AWS access merely because it is the model provider. The Python application owns AWS credentials, authorizes tool execution, validates inputs, calls Boto3, and sends only the necessary evidence to the model.

## Initial development approach

Develop and test locally before recreating the AWS lab. Use the existing AWS CLI profile only when live AWS calls are intentionally tested; unit tests should use mocked AWS responses and must not require provisioned infrastructure.

- Language: Python 3.11+.
- AWS SDK: boto3.
- Model platform: Amazon Bedrock Runtime / Converse API, with tool use where supported by the selected model.
- Initial region: ap-southeast-2.
- Local credentials: AWS profile stack-of-dreams; never put access keys in source files or committed environment files.
- Permissions: read-only AWS API access for specific diagnostic operations.

## Initial diagnostic capabilities

| Capability | Purpose | AWS API family |
|---|---|---|
| list_lab_instances | Discover lab EC2 instances using stable tags | EC2 DescribeInstances |
| get_instance_status | Retrieve instance state and EC2 status checks | EC2 DescribeInstances, DescribeInstanceStatus |
| get_ec2_metrics | Retrieve a bounded time window of CPU/network metrics | CloudWatch GetMetricData |
| list_active_alarms | Return current alarm state and state reason | CloudWatch DescribeAlarms |
| get_alb_target_health | Report target health and reason codes | ELBv2 DescribeTargetHealth |
| query_application_logs | Query a named log group for a bounded time range | CloudWatch Logs APIs |

## Safety and reliability rules

- Read-only by design: no start/stop/reboot/terminate, security-group edits, Terraform apply/destroy, or database writes.
- Validate tool inputs and enforce maximum time ranges, result counts, and log-query limits.
- Use explicit region configuration and handle AWS throttling, missing resources, and access-denied errors cleanly.
- Return concise structured evidence with timestamps, units, resource identifiers, and source API context.
- Do not return secrets, user data, environment variables, credentials, or full configuration blobs.
- Treat model-generated tool requests as untrusted input. Allowlist tool names, validate every argument, and enforce authorization in application code.
- Require human approval for any future mutating action.

## Delivery sequence

- [ ] Define CloudWatch telemetry requirements and incident scenarios.
- [ ] Implement Python/Boto3 diagnostics with unit tests and mocked AWS responses.
- [ ] Verify read-only AWS permissions and resource discovery when the lab is available.
- [ ] Integrate the diagnostic functions with Bedrock Converse tool use.
- [ ] Add structured incident reports and evidence citations/links.
- [ ] Simulate incidents and evaluate accuracy, latency, and cost.
- [ ] Revisit infrastructure deployment only after the software workflow is ready.

## Definition of done

A developer can run the local Python application, invoke bounded diagnostic functions, submit their structured results to an Amazon Bedrock model, and receive a useful incident analysis without requiring MCP or provisioning AWS infrastructure for the unit test suite.
