# DevSync incident simulation scenarios

Run these only after an approved lab deployment. Start with manual load generation and read-only investigation; do not automate disruptive faults.

| Scenario | Signal to observe | Expected investigation evidence |
|---|---|---|
| Application CPU pressure | EC2 CPUUtilization, host CPU metrics | Instance identity/state, recent CPU samples, active alarms |
| Host memory pressure | DevSync/Host mem_used_percent | Memory trend from CloudWatch Agent; compare against service symptoms |
| Disk pressure | DevSync/Host disk_used_percent | Root filesystem usage trend and host logs |
| ALB target unhealthy | UnHealthyHostCount and target health reason | ALB target state, reason code, affected target identity |
| Application 5xx | HTTPCode_Target_5XX_Count / HTTPCode_ELB_5XX_Count | Distinguish target-generated from ALB-generated errors |
| RDS pressure | RDS CPU, freeable memory, free storage, connections | RDS status and relevant CloudWatch metrics |
| Host bootstrap failure | cloud-init-output.log and agent logs | User-data/package/agent failure evidence |

## Investigation prompt examples

- "Check all active alarms and summarize the affected DevSync resources."
- "Inspect the application instances and compare their EC2 status and recent CPU/network metrics."
- "Check the DevSync load balancer target health and explain any unhealthy target reason."
- "Review RDS instance status and identify what additional metrics are needed to assess database pressure."

## Validation rubric

For each test, record:
- What fault was introduced and how it was safely reverted.
- Which CloudWatch signal detected it and detection delay.
- Which AWS facts the diagnostic tools returned.
- Whether the model separated evidence from hypotheses.
- Whether the report severity, confidence, impact and next checks were justified.
- Bedrock token usage, latency and approximate cost.

Never introduce production faults. Keep experiments isolated to the lab and manually approve any action that changes infrastructure.
