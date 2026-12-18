# CloudWatch dashboard design

Build one operational dashboard after the lab is recreated and the metric dimensions are confirmed.

## Row 1 — Service health

- ALB request count.
- ALB healthy and unhealthy target counts.
- Target response time (average and p95 where supported by metric math/statistics).
- ALB-generated 5xx and target-generated 5xx counts.

## Row 2 — Application EC2

For each application instance:
- CPU utilization and EC2 status checks.
- Memory utilization from the DevSync/Host namespace.
- Root filesystem used percentage.
- Network in/out and disk I/O.

## Row 3 — Data tier

- RDS CPU utilization, freeable memory, free storage, and database connections.
- MongoDB/Redis host CPU, memory, disk, and network metrics from the CloudWatch Agent.

## Row 4 — Logs and alarms

- Widgets showing active alarm states.
- Links/widgets for the system, security, and cloud-init log groups.
- Add application container log groups only after the Docker logging configuration and log contents are reviewed.

## Dimension discipline

Use the actual ALB, target-group, DB identifier, and EC2 instance dimensions discovered after deployment. Do not commit transient resource IDs, IP addresses, or endpoints into dashboard definitions.

The dashboard is a design specification only; it does not provision CloudWatch resources.
