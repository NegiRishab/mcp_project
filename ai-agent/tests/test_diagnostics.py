from datetime import datetime, timezone

import pytest

from devsync_aiops.diagnostics import AwsDiagnostics


class Paginator:
    def paginate(self, **kwargs):
        return [{"Reservations": [{"Instances": [{
            "InstanceId": "i-12345678",
            "Tags": [{"Key": "Name", "Value": "devsync-aiops-lab-app-1"}],
            "State": {"Name": "running"}, "InstanceType": "t3.small",
            "Placement": {"AvailabilityZone": "ap-southeast-2a"},
            "PrivateIpAddress": "10.0.1.10",
        }]}]}]


class Ec2:
    def get_paginator(self, name):
        return Paginator()

    def describe_instances(self, **kwargs):
        return {"Reservations": [{"Instances": [{
            "InstanceId": "i-12345678",
            "Tags": [{"Key": "Name", "Value": "devsync-aiops-lab-app-1"}],
            "State": {"Name": "running"},
        }]}]}

    def describe_instance_status(self, **kwargs):
        return {"InstanceStatuses": [{
            "SystemStatus": {"Status": "ok"}, "InstanceStatus": {"Status": "ok"}
        }]}


class CloudWatch:
    def get_metric_data(self, **kwargs):
        return {"MetricDataResults": [{
            "Label": "CPUUtilization", "Timestamps": [datetime.now(timezone.utc)], "Values": [12.5]
        }]}

    def describe_alarms(self, **kwargs):
        return {"MetricAlarms": []}


def make_diagnostics(ec2=None):
    return AwsDiagnostics(ec2=ec2 or Ec2(), cloudwatch=CloudWatch(),
                          elbv2=object(), rds=object())


def test_list_lab_instances_returns_sanitized_inventory():
    result = make_diagnostics().list_lab_instances()
    assert result["count"] == 1
    assert result["instances"][0]["name"] == "devsync-aiops-lab-app-1"


def test_instance_health_rejects_outside_lab():
    class Outside(Ec2):
        def describe_instances(self, **kwargs):
            return {"Reservations": [{"Instances": [{
                "InstanceId": "i-12345678", "Tags": [{"Key": "Name", "Value": "unrelated"}],
                "State": {"Name": "running"},
            }]}]}
    result = make_diagnostics(Outside()).get_instance_health("i-12345678")
    assert "outside the configured lab" in result["error"]


def test_metrics_are_bounded_and_return_values():
    result = make_diagnostics().get_ec2_metrics("i-12345678", hours=2)
    assert result["period_hours"] == 2
    assert result["metrics"]["CPUUtilization"][0]["value"] == 12.5
    with pytest.raises(ValueError):
        make_diagnostics().get_ec2_metrics("i-12345678", hours=24)


def test_instance_id_validation():
    with pytest.raises(ValueError):
        make_diagnostics().get_instance_health("not-an-instance")


def test_alarm_list_returns_empty_state():
    assert make_diagnostics().list_active_alarms()["count"] == 0


def test_rds_metrics_reject_resources_outside_lab():
    with pytest.raises(ValueError):
        make_diagnostics().get_rds_metrics("unrelated-database")
