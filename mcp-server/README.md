# DevSync AWS Diagnostics MCP Server

A local, read-only MCP server for inspecting the DevSync AWS lab. The first milestone exposes two tools:

- list_lab_instances — discovers lab EC2 instances using the Name tag prefix.
- get_instance_status — reports state and EC2 system/instance health checks for a verified lab instance.

The server does not start, stop, reboot, terminate, or modify AWS resources. It does not read user data, environment variables, credentials, or application secrets.

## Requirements

- Python 3.11 or newer.
- uv (recommended) or pip.
- An AWS CLI profile configured on your workstation with permission to call the EC2 read APIs listed below. The current development default is stack-of-dreams.

## Configure

From this directory:

```bash
uv sync --extra dev
```

Defaults:

- AWS profile: stack-of-dreams
- AWS region: ap-southeast-2
- EC2 Name tag prefix: devsync-mcp-lab

Override the prefix if the Terraform project naming changes:

```bash
MCP_RESOURCE_NAME_PREFIX=devsync-mcp-lab uv run mcp dev src/devsync_mcp_server/server.py
```

The MCP Inspector requires Node.js/npx. The server itself uses stdio and does not open a network port.

## Run tests

```bash
uv run pytest
```

Tests use a fake EC2 client and do not require live AWS infrastructure or credentials.

## Run directly

```bash
uv run python -m devsync_mcp_server.server
```

Direct execution waits for an MCP host on stdin/stdout. Use the Inspector command above for interactive development.

## IAM permissions

The local identity needs only these read operations for the initial tools:

- ec2:DescribeInstances
- ec2:DescribeInstanceStatus

These EC2 describe operations require resource-level access to be granted with Resource "*". For stronger isolation, create a dedicated IAM policy/profile containing only these actions rather than using an administrator identity. Do not add write actions to the MCP server's identity.
