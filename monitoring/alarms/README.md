# CloudWatch alarm thresholds

These are initial lab thresholds, not production SLOs. Tune them after observing normal DevSync traffic. Terraform creates the alarms below; they remain inactive until the monitoring module is applied.

| Scope | Metric | Threshold | Evaluation |
|---|---|---:|---|
| Each app EC2 | AWS/EC2 CPUUtilization | >= 80% | 2 consecutive 5-minute periods |
| Each app EC2 | AWS/EC2 StatusCheckFailed | >= 1 | 2 consecutive 1-minute periods |
| ALB target group | AWS/ApplicationELB UnHealthyHostCount | >= 1 | 2 consecutive 1-minute periods |
| ALB target group | AWS/ApplicationELB HTTPCode_Target_5XX_Count | >= 5 | 1 five-minute period |
| RDS PostgreSQL | AWS/RDS CPUUtilization | >= 80% | 2 consecutive 5-minute periods |
| RDS PostgreSQL | AWS/RDS FreeStorageSpace | < 5 GiB | 2 consecutive 5-minute periods |

## Important behavior

- EC2 memory and disk metrics are custom metrics from the CloudWatch Agent; they are displayed on the dashboard but do not currently have alarms.
- The initial alarm set has no SNS actions and performs no remediation.
- Missing-data treatment is configured per metric to avoid treating missing telemetry as a confirmed incident.
- Low-traffic 5xx counts can be noisy. Inspect request volume and tune thresholds after observing normal operation.
- Review CloudWatch alarm charges before applying the Terraform monitoring module.
