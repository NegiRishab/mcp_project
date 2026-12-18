from __future__ import annotations

from datetime import datetime, timedelta, timezone
from typing import Any


class AwsDiagnostics:
    """Small, read-only and bounded AWS evidence collector."""

    def __init__(self, session: Any | None = None, *, ec2: Any | None = None,
                 cloudwatch: Any | None = None, elbv2: Any | None = None,
                 rds: Any | None = None, prefix: str = "devsync-aiops-lab") -> None:
        self.prefix = prefix
        if session is not None:
            ec2 = ec2 or session.client("ec2")
            cloudwatch = cloudwatch or session.client("cloudwatch")
            elbv2 = elbv2 or session.client("elbv2")
            rds = rds or session.client("rds")
        self.ec2, self.cloudwatch, self.elbv2, self.rds = ec2, cloudwatch, elbv2, rds

    def list_lab_instances(self, limit: int = 25) -> dict[str, Any]:
        limit = _bounded_int(limit, 1, 50, "limit")
        paginator = self.ec2.get_paginator("describe_instances")
        items: list[dict[str, Any]] = []
        for page in paginator.paginate(
            Filters=[{"Name": "tag:Name", "Values": [f"{self.prefix}*"]}],
            PaginationConfig={"MaxItems": limit},
        ):
            for reservation in page.get("Reservations", []):
                for instance in reservation.get("Instances", []):
                    tags = {t["Key"]: t["Value"] for t in instance.get("Tags", [])}
                    items.append({
                        "instance_id": instance.get("InstanceId"),
                        "name": tags.get("Name", "unnamed"),
                        "state": instance.get("State", {}).get("Name", "unknown"),
                        "instance_type": instance.get("InstanceType"),
                        "availability_zone": instance.get("Placement", {}).get("AvailabilityZone"),
                        "private_ip": instance.get("PrivateIpAddress"),
                    })
                    if len(items) >= limit:
                        break
                if len(items) >= limit:
                    break
            if len(items) >= limit:
                break
        return {"count": len(items), "instances": items}

    def get_instance_health(self, instance_id: str) -> dict[str, Any]:
        _validate_instance_id(instance_id)
        response = self.ec2.describe_instances(InstanceIds=[instance_id])
        found = [i for r in response.get("Reservations", []) for i in r.get("Instances", [])]
        if not found:
            return {"instance_id": instance_id, "error": "Instance not found"}
        tags = {t["Key"]: t["Value"] for t in found[0].get("Tags", [])}
        if not tags.get("Name", "").startswith(self.prefix):
            return {"instance_id": instance_id, "error": "Instance is outside the configured lab"}
        statuses = self.ec2.describe_instance_status(
            InstanceIds=[instance_id], IncludeAllInstances=True
        ).get("InstanceStatuses", [])
        checks = statuses[0] if statuses else {}
        return {
            "instance_id": instance_id, "name": tags.get("Name"),
            "state": found[0].get("State", {}).get("Name", "unknown"),
            "system_status": checks.get("SystemStatus", {}).get("Status", "not-reported"),
            "instance_status": checks.get("InstanceStatus", {}).get("Status", "not-reported"),
        }

    def get_ec2_metrics(self, instance_id: str, hours: int = 1) -> dict[str, Any]:
        _validate_instance_id(instance_id)
        hours = _bounded_int(hours, 1, 6, "hours")
        health = self.get_instance_health(instance_id)
        if "error" in health:
            return health
        end = datetime.now(timezone.utc).replace(second=0, microsecond=0)
        start = end - timedelta(hours=hours)
        queries = []
        for namespace, metric, stat, query_id in (
            ("AWS/EC2", "CPUUtilization", "Average", "cpu"),
            ("AWS/EC2", "NetworkIn", "Sum", "network_in"),
            ("AWS/EC2", "NetworkOut", "Sum", "network_out"),
            ("AWS/EC2", "StatusCheckFailed", "Maximum", "status_failed"),
            ("DevSync/Host", "mem_used_percent", "Average", "memory_used_percent"),
            ("DevSync/Host", "disk_used_percent", "Maximum", "root_disk_used_percent"),
        ):
            queries.append({
                "Id": query_id,
                "MetricStat": {"Metric": {
                    "Namespace": namespace, "MetricName": metric,
                    "Dimensions": [{"Name": "InstanceId", "Value": instance_id}],
                }, "Period": 300, "Stat": stat},
                "ReturnData": True,
            })
        response = self.cloudwatch.get_metric_data(
            MetricDataQueries=queries, StartTime=start, EndTime=end, ScanBy="TimestampAscending"
        )
        metrics = {}
        for result in response.get("MetricDataResults", []):
            metrics[result["Label"]] = [
                {"timestamp": ts.isoformat(), "value": value}
                for ts, value in zip(result.get("Timestamps", []), result.get("Values", []))
            ]
        return {"instance_id": instance_id, "period_hours": hours, "metrics": metrics}

    def list_active_alarms(self, limit: int = 25) -> dict[str, Any]:
        limit = _bounded_int(limit, 1, 50, "limit")
        alarms, token = [], None
        while len(alarms) < limit:
            args = {"StateValue": "ALARM", "MaxRecords": min(100, limit - len(alarms))}
            if token:
                args["NextToken"] = token
            page = self.cloudwatch.describe_alarms(**args)
            for alarm in page.get("MetricAlarms", []):
                updated = alarm.get("StateUpdatedTimestamp")
                alarms.append({
                    "name": alarm.get("AlarmName"), "state_reason": alarm.get("StateReason"),
                    "updated_at": updated.isoformat() if updated else None,
                    "namespace": alarm.get("Namespace"), "metric": alarm.get("MetricName"),
                    "dimensions": alarm.get("Dimensions", []),
                })
            token = page.get("NextToken")
            if not token:
                break
        return {"count": len(alarms), "alarms": alarms}

    def get_load_balancer_target_health(self) -> dict[str, Any]:
        lbs = self.elbv2.describe_load_balancers().get("LoadBalancers", [])
        matches = []
        for lb in lbs:
            tags = self.elbv2.describe_tags(ResourceArns=[lb["LoadBalancerArn"]])
            values = tags.get("TagDescriptions", [{}])[0].get("Tags", [])
            name = next((t["Value"] for t in values if t["Key"] == "Name"), "")
            if name.startswith(self.prefix):
                matches.append({"arn": lb["LoadBalancerArn"], "name": name,
                                "state": lb.get("State", {}).get("Code")})
        output = []
        for lb in matches[:5]:
            groups = self.elbv2.describe_target_groups(LoadBalancerArn=lb["arn"]).get("TargetGroups", [])
            target_groups = []
            for group in groups[:10]:
                health = self.elbv2.describe_target_health(TargetGroupArn=group["TargetGroupArn"])
                target_groups.append({
                    "name": group.get("TargetGroupName"),
                    "targets": [{
                        "id": t.get("Target", {}).get("Id"),
                        "port": t.get("Target", {}).get("Port"),
                        "state": t.get("TargetHealth", {}).get("State"),
                        "reason": t.get("TargetHealth", {}).get("Reason"),
                    } for t in health.get("TargetHealthDescriptions", [])[:25]],
                })
            output.append({"name": lb["name"], "state": lb["state"], "target_groups": target_groups})
        return {"load_balancers_found": len(output), "load_balancers": output}

    def get_rds_metrics(self, identifier: str, hours: int = 1) -> dict[str, Any]:
        if (not isinstance(identifier, str) or not identifier.startswith(self.prefix)
                or len(identifier) > 63 or not identifier.replace("-", "").isalnum()):
            raise ValueError("identifier must be a valid RDS identifier in the configured lab")
        hours = _bounded_int(hours, 1, 6, "hours")
        end = datetime.now(timezone.utc).replace(second=0, microsecond=0)
        start = end - timedelta(hours=hours)
        metrics = (
            ("CPUUtilization", "Average", "cpu"),
            ("FreeableMemory", "Average", "freeable_memory"),
            ("FreeStorageSpace", "Minimum", "free_storage"),
            ("DatabaseConnections", "Maximum", "connections"),
        )
        queries = [{
            "Id": query_id,
            "MetricStat": {"Metric": {
                "Namespace": "AWS/RDS", "MetricName": metric,
                "Dimensions": [{"Name": "DBInstanceIdentifier", "Value": identifier}],
            }, "Period": 300, "Stat": stat},
            "ReturnData": True,
        } for metric, stat, query_id in metrics]
        response = self.cloudwatch.get_metric_data(
            MetricDataQueries=queries, StartTime=start, EndTime=end, ScanBy="TimestampAscending"
        )
        values = {
            result["Label"]: [
                {"timestamp": ts.isoformat(), "value": value}
                for ts, value in zip(result.get("Timestamps", []), result.get("Values", []))
            ]
            for result in response.get("MetricDataResults", [])
        }
        return {"db_instance_identifier": identifier, "period_hours": hours, "metrics": values}

    def get_rds_health(self, limit: int = 10) -> dict[str, Any]:
        limit = _bounded_int(limit, 1, 20, "limit")
        dbs = self.rds.describe_db_instances().get("DBInstances", [])
        results = []
        for db in dbs:
            if not db.get("DBInstanceIdentifier", "").startswith(self.prefix):
                continue
            results.append({
                "identifier": db.get("DBInstanceIdentifier"), "status": db.get("DBInstanceStatus"),
                "engine": db.get("Engine"), "instance_class": db.get("DBInstanceClass"),
                "multi_az": db.get("MultiAZ"), "storage_encrypted": db.get("StorageEncrypted"),
                "publicly_accessible": db.get("PubliclyAccessible"),
                "endpoint_port": db.get("Endpoint", {}).get("Port"),
            })
            if len(results) >= limit:
                break
        return {"count": len(results), "databases": results}


def _bounded_int(value: int, low: int, high: int, name: str) -> int:
    if isinstance(value, bool) or not isinstance(value, int) or not low <= value <= high:
        raise ValueError(f"{name} must be an integer between {low} and {high}")
    return value


def _validate_instance_id(value: str) -> None:
    if not isinstance(value, str) or not value.startswith("i-") or not 8 <= len(value) <= 19:
        raise ValueError("instance_id must be a valid EC2 instance ID")
