# Alarm design

These are proposed initial lab thresholds, not production SLOs. Tune them after observing normal DevSync traffic. No alarms are created by these documents.

## EC2 application instances

| Signal | Metric | Initial condition | Evaluation |
|---|---|---:|---|
| High CPU | AWS/EC2 CPUUtilization | >= 80% | 5 minutes |
| Instance status failure | AWS/EC2 StatusCheckFailed | >= 1 | 2 of 2 periods |
| High memory | DevSync/Host mem_used_percent | >= 85% | 5 minutes |
| High root disk usage | DevSync/Host disk_used_percent | >= 85% | 5 minutes |

EC2 basic monitoring does not publish memory utilization. Memory and disk metrics require the CloudWatch Agent configuration and an instance role that permits publishing custom metrics.

## Application Load Balancer

Use the ALB dimensions for the lab load balancer and target group.

| Signal | Metric | Initial condition |
|---|---|---:|
| Unhealthy targets | UnHealthyHostCount | >= 1 for 2 periods |
| Target-side server errors | HTTPCode_Target_5XX_Count | >= 5 in 5 minutes |
| Load-balancer errors | HTTPCode_ELB_5XX_Count | >= 5 in 5 minutes |
| Slow responses | TargetResponseTime | > 1 second for 3 periods |

For low-traffic test periods, count-based thresholds can be noisy. Treat them as lab starting points and inspect the underlying request volume.

## RDS PostgreSQL

| Signal | Metric | Initial condition |
|---|---|---:|
| High CPU | CPUUtilization | >= 80% for 5 minutes |
| Low free storage | FreeStorageSpace | < 5 GiB |
| High connections | DatabaseConnections | Establish baseline first |

RDS thresholds must be adjusted to the selected DB instance class and allocated storage. Avoid alerting on a generic connection count before observing the workload.

## Alarm behavior

- Use missing-data treatment deliberately; a missing custom metric can indicate an agent or instance problem.
- Start with alarm state changes only; notification integrations are a later phase.
- Avoid automatic EC2 or database remediation.
- Record the alarm name, state reason, timestamp, dimensions, and metric period for later AI investigation.
