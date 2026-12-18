"""Read-only EC2 diagnostic operations."""

from __future__ import annotations

import re
from typing import Any

import boto3
from botocore.exceptions import BotoCoreError, ClientError


_INSTANCE_ID_PATTERN = re.compile(r"^i-[0-9a-f]{8,17}$")


class Ec2Diagnostics:
    """Expose bounded, read-only EC2 diagnostics for resources in one lab."""

    def __init__(
        self,
        ec2_client: Any | None = None,
        resource_name_prefix: str = "devsync-mcp-lab",
        aws_region: str = "ap-southeast-2",
        aws_profile: str | None = "stack-of-dreams",
    ) -> None:
        self._ec2 = ec2_client
        self._resource_name_prefix = resource_name_prefix
        self._aws_region = aws_region
        self._aws_profile = aws_profile
        self._name_filter = f"{resource_name_prefix}*"

    @property
    def ec2(self) -> Any:
        """Create the AWS client only when a tool is actually called."""
        if self._ec2 is None:
            session = boto3.Session(
                profile_name=self._aws_profile,
                region_name=self._aws_region,
            )
            self._ec2 = session.client("ec2")
        return self._ec2

    def list_lab_instances(self) -> dict[str, Any]:
        """List EC2 instances whose Name tag belongs to this lab prefix."""
        instances: list[dict[str, Any]] = []
        request: dict[str, Any] = {
            "Filters": [
                {"Name": "tag:Name", "Values": [self._name_filter]},
            ],
            "MaxResults": 100,
        }

        try:
            while True:
                response = self.ec2.describe_instances(**request)
                for reservation in response.get("Reservations", []):
                    for instance in reservation.get("Instances", []):
                        instances.append(self._serialize_instance(instance))

                next_token = response.get("NextToken")
                if not next_token:
                    break
                request["NextToken"] = next_token

        except (ClientError, BotoCoreError) as exc:
            return {"ok": False, "error": self._safe_aws_error(exc)}

        instances.sort(key=lambda item: (item["name"] or "", item["instance_id"]))
        return {"ok": True, "count": len(instances), "instances": instances}

    def get_instance_status(self, instance_id: str) -> dict[str, Any]:
        """Return state and EC2 health checks for an instance in this lab."""
        if not _INSTANCE_ID_PATTERN.fullmatch(instance_id):
            return {
                "ok": False,
                "error": {
                    "code": "InvalidInstanceId",
                    "message": "Provide a valid EC2 instance ID.",
                },
            }

        try:
            response = self.ec2.describe_instances(
                InstanceIds=[instance_id],
                Filters=[
                    {"Name": "tag:Name", "Values": [self._name_filter]},
                ],
            )
            matches = [
                instance
                for reservation in response.get("Reservations", [])
                for instance in reservation.get("Instances", [])
            ]
            if not matches:
                return {
                    "ok": False,
                    "error": {
                        "code": "LabInstanceNotFound",
                        "message": "The instance was not found in the configured lab.",
                    },
                }

            instance = self._serialize_instance(matches[0])
            status_response = self.ec2.describe_instance_status(
                InstanceIds=[instance_id],
                IncludeAllInstances=True,
            )
            status_items = status_response.get("InstanceStatuses", [])
            checks = status_items[0] if status_items else {}

            return {
                "ok": True,
                "instance": instance,
                "checks": {
                    "system": self._check_status(checks.get("SystemStatus")),
                    "instance": self._check_status(checks.get("InstanceStatus")),
                },
            }

        except (ClientError, BotoCoreError) as exc:
            return {"ok": False, "error": self._safe_aws_error(exc)}

    @staticmethod
    def _serialize_instance(instance: dict[str, Any]) -> dict[str, Any]:
        tags = {tag["Key"]: tag["Value"] for tag in instance.get("Tags", [])}
        state = instance.get("State", {})
        return {
            "instance_id": instance.get("InstanceId"),
            "name": tags.get("Name"),
            "state": state.get("Name", "unknown"),
            "instance_type": instance.get("InstanceType"),
            "availability_zone": instance.get("Placement", {}).get(
                "AvailabilityZone"
            ),
            "private_ip": instance.get("PrivateIpAddress"),
        }

    @staticmethod
    def _check_status(check: dict[str, Any] | None) -> dict[str, Any]:
        if not check:
            return {"status": "not-reported", "details": []}
        return {
            "status": check.get("Status", "not-reported"),
            "details": [
                {
                    "name": detail.get("Name"),
                    "status": detail.get("Status"),
                }
                for detail in check.get("Details", [])
            ],
        }

    @staticmethod
    def _safe_aws_error(exc: Exception) -> dict[str, str]:
        if isinstance(exc, ClientError):
            error = exc.response.get("Error", {})
            return {
                "code": str(error.get("Code", "AWSClientError")),
                "message": "AWS rejected the diagnostic request. Check IAM permissions and resource state.",
            }
        return {
            "code": "AWSServiceError",
            "message": "The AWS SDK could not complete the diagnostic request.",
        }
