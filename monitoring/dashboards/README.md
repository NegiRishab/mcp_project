# CloudWatch operations dashboard

Terraform creates one dashboard named from the configured project/environment prefix.

## Widgets

- ALB request count and average target response time.
- ALB unhealthy targets and target-generated 5xx count.
- Each application EC2 instance's CPU and memory utilization.
- Each application EC2 instance's root disk utilization.
- RDS PostgreSQL CPU, freeable memory and database connections.

## Dimensions

The dashboard uses actual ALB, target-group, RDS and EC2 identifiers exported by Terraform modules. Do not commit transient resource IDs, IP addresses or endpoints into dashboard definitions.

## Future additions

- Alarm state summary.
- Host and application log links.
- Container/application metrics after log and metric collection has been reviewed.
- Redis and MongoDB-specific metrics after their exporters/agent integration is chosen.

The dashboard is created only when Terraform is applied. Review dashboard pricing and expected metric charges before deployment.
