# MCP foundation

## Goal

Build a read-only Model Context Protocol (MCP) server that gives an AI investigation workflow safe, structured access to DevSync's operational evidence in AWS. The server is a diagnostic interface, not an autonomous infrastructure operator.

## MCP roles and separation of responsibilities

- **MCP host** — the AI application/orchestrator we will build. It owns the investigation flow and user interaction.
- **MCP client** — a component inside that host. It connects to MCP servers, discovers their tools, and invokes them using the MCP protocol.
- **MCP server** — exposes narrowly scoped tools and returns structured evidence. Our first server queries AWS APIs.
- **Model provider** — Amazon Bedrock supplies the language model. Bedrock is not automatically an MCP client; our host will translate model tool-use requests into MCP client calls and pass the results back to the model.
- **Telemetry layer** — CloudWatch Agent and AWS integrations collect host, container, application, ALB, and database signals.
- **Human operator** — reviews findings and decides what action to take. Any future remediation must be separately designed with explicit approval and least privilege.

MCP standardizes how the host discovers and invokes tools. It does not itself collect telemetry, provide an LLM, or automatically remediate incidents.

## Initial architecture

For the first development milestone, run the MCP server locally on the developer workstation using the MCP stdio transport and the existing AWS CLI profile. This avoids keeping an always-on server in AWS while we build and test the tool contract. Later, choose a deployment/transport model once the Bedrock integration architecture is settled.

- Language: Python 3.11+.
- SDK: official MCP Python SDK v2 (MCPServer API).
- AWS API client: boto3.
- Initial transport: stdio.
- Initial AWS region: ap-southeast-2.
- Local credentials: AWS profile stack-of-dreams; do not place access keys in source files or environment files committed to Git.
- Permissions: read-only AWS API access for the specific diagnostic operations.
- Resource discovery: use the stable EC2 Name tag prefix devsync-mcp-lab-*, not captured instance IDs or private IP addresses.

The official SDK's current v2 API uses the MCPServer class from mcp.server; older v1 examples using FastMCP are not interchangeable. See the official [Python SDK](https://github.com/modelcontextprotocol/python-sdk), [running the server](https://py.sdk.modelcontextprotocol.io/run/), and [v1-to-v2 migration guide](https://py.sdk.modelcontextprotocol.io/migration/).

## First tool set

Implement and test tools incrementally:

| Tool | Purpose | AWS API family |
|---|---|---|
| list_lab_instances | Find tagged lab EC2 instances and report ID, name, state, AZ, and private IP | EC2 DescribeInstances |
| get_instance_status | Return EC2 state and system/instance status checks | EC2 DescribeInstances, DescribeInstanceStatus |
| get_ec2_metrics | Retrieve a bounded time window of CPU/network metrics | CloudWatch GetMetricData |
| list_active_alarms | Return current alarm state and recent state reason | CloudWatch DescribeAlarms |
| get_alb_target_health | Report target health and reason codes for the lab ALB | ELBv2 DescribeTargetHealth |
| query_application_logs | Query a named log group for a bounded time range | CloudWatch Logs APIs |

The first milestone implements only instance discovery and instance status. Add metrics, alarms, ALB, and logs after the basic MCP lifecycle and tests work.

## Safety and reliability rules

- Read-only by design: no start/stop/reboot/terminate, security-group edits, Terraform apply/destroy, or database writes.
- Validate all tool inputs; enforce maximum time ranges, result counts, and log-query limits.
- Use explicit region configuration and handle AWS throttling, missing resources, and access-denied errors cleanly.
- Return concise structured results with timestamps, units, resource identifiers, and source API context.
- Do not return secrets, user data, environment variables, credentials, or full configuration blobs.
- Never assume that a captured resource ID or private IP is still valid after infrastructure recreation.
- Add unit tests with mocked AWS responses; do not require live AWS resources for the core test suite.

## Build sequence

- [x] Define repository package layout and Python dependency management.
- [x] Create a minimal MCP server and register the initial tools.
- [x] Implement list_lab_instances using stable Name tags.
- [x] Implement get_instance_status with input validation and lab-scope checks.
- [ ] Run the local unit and MCP in-memory integration tests.
- [ ] Verify tool discovery and invocation using MCP Inspector.
- [ ] Add CloudWatch metrics, alarms, ALB health, and log-query tools.
- [ ] Connect the server to the Bedrock-powered investigation workflow.
- [ ] Revisit deployment and infrastructure only when the software integration is ready.

## Definition of done for the first milestone

A developer can start the server locally, discover its tools through an MCP client, call the two initial diagnostic tools, receive structured output (including a useful empty result when the lab is destroyed), and run the automated tests without provisioning AWS infrastructure.
