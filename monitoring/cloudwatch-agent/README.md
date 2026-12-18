# CloudWatch Agent configuration

The initial configuration targets the Amazon Linux 2023 AMI used by the EC2 compute module.

## Collected signals

- Host metrics every 60 seconds: CPU breakdown, root filesystem usage/inodes, disk I/O, memory utilization, TCP connection states, and swap utilization.
- Host logs: `/var/log/messages`, `/var/log/secure`, and `/var/log/cloud-init-output.log`.
- Log retention: 14 days for each configured log group.

## Install and validate (on a rebuilt test instance)

Install the package:

```bash
sudo dnf install -y amazon-cloudwatch-agent
```

Copy `amazon-cloudwatch-agent.json` to:

```text
/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
```

Validate the JSON locally, then start the agent:

```bash
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
  -s
```

Check agent status and logs:

```bash
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
sudo tail -n 100 /opt/aws/amazon-cloudwatch-agent/logs/amazon-cloudwatch-agent.log
```

## IAM and safety

- Attach an EC2 instance role with the CloudWatch Agent policy (or an equivalent least-privilege custom policy). Never configure static AWS access keys on the instance.
- Confirm the instance can reach CloudWatch endpoints through its network path.
- This first version intentionally does not collect Docker JSON log files. Before enabling container logs, verify Docker's log driver and rotation, inspect representative output for secrets, and decide whether application-level redaction is needed.
- Do not collect `.env` files, environment variables, user data, or arbitrary configuration files.
- Review CloudWatch ingestion, storage, and custom metric costs before enabling this configuration on running instances.
- This file is configuration only; it does not install software or create AWS resources.
