# Log collection plan

## Initial log groups

The CloudWatch Agent configuration currently collects these Amazon Linux 2023 host logs:

| Source | Log group | Retention |
|---|---|---:|
| /var/log/messages | /devsync/host/system | 14 days |
| /var/log/secure | /devsync/host/security | 14 days |
| /var/log/cloud-init-output.log | /devsync/host/cloud-init | 14 days |

## Application logs — pending validation

Do not enable Docker container log collection yet. Before adding it:

1. Inspect the Docker logging driver configured on the rebuilt hosts.
2. Confirm Docker log rotation and the actual container log paths.
3. Inspect sample output for passwords, tokens, authorization headers, database connection strings, and personal data.
4. Decide whether application-side redaction is required.
5. Define one log group per service (frontend, backend, chat, MongoDB, Redis) with short retention for the lab.
6. Test that a known non-sensitive error can be found in CloudWatch Logs Insights.

Never collect .env files, container environment variables, application config files, private keys, or arbitrary directories.

## Querying and cost controls

- Use short retention (initially 14 days) for the lab.
- Keep log collection scoped to required files and services.
- Avoid high-volume debug logs unless investigating a specific issue.
- Bound Logs Insights query time ranges and result counts in the future diagnostic application.
