from devsync_mcp_server.diagnostics import Ec2Diagnostics


class FakeEc2:
    def __init__(self):
        self.instance_response = {
            "Reservations": [
                {
                    "Instances": [
                        {
                            "InstanceId": "i-0123456789abcdef0",
                            "InstanceType": "t3.small",
                            "PrivateIpAddress": "10.50.11.245",
                            "Placement": {"AvailabilityZone": "ap-southeast-2a"},
                            "State": {"Name": "running"},
                            "Tags": [{"Key": "Name", "Value": "devsync-mcp-lab-mongo-redis"}],
                        }
                    ]
                }
            ]
        }
        self.status_response = {
            "InstanceStatuses": [
                {
                    "SystemStatus": {"Status": "ok", "Details": []},
                    "InstanceStatus": {"Status": "ok", "Details": []},
                }
            ]
        }
        self.describe_instance_calls = []
        self.describe_status_calls = []

    def describe_instances(self, **kwargs):
        self.describe_instance_calls.append(kwargs)
        return self.instance_response

    def describe_instance_status(self, **kwargs):
        self.describe_status_calls.append(kwargs)
        return self.status_response


def test_list_lab_instances_returns_only_serialized_diagnostics():
    ec2 = FakeEc2()
    diagnostics = Ec2Diagnostics(ec2, "devsync-mcp-lab")

    result = diagnostics.list_lab_instances()

    assert result["ok"] is True
    assert result["count"] == 1
    assert result["instances"][0]["instance_id"] == "i-0123456789abcdef0"
    assert result["instances"][0]["name"] == "devsync-mcp-lab-mongo-redis"
    assert "Tags" not in result["instances"][0]
    assert ec2.describe_instance_calls[0]["Filters"][0]["Name"] == "tag:Name"


def test_get_instance_status_returns_state_and_health_checks():
    ec2 = FakeEc2()
    diagnostics = Ec2Diagnostics(ec2, "devsync-mcp-lab")

    result = diagnostics.get_instance_status("i-0123456789abcdef0")

    assert result["ok"] is True
    assert result["instance"]["state"] == "running"
    assert result["checks"]["system"]["status"] == "ok"
    assert result["checks"]["instance"]["status"] == "ok"
    assert ec2.describe_status_calls[0]["IncludeAllInstances"] is True


def test_get_instance_status_rejects_malformed_id_before_aws_call():
    ec2 = FakeEc2()
    diagnostics = Ec2Diagnostics(ec2, "devsync-mcp-lab")

    result = diagnostics.get_instance_status("not-an-instance-id")

    assert result["ok"] is False
    assert result["error"]["code"] == "InvalidInstanceId"
    assert ec2.describe_instance_calls == []


def test_get_instance_status_does_not_inspect_instance_outside_lab():
    ec2 = FakeEc2()
    ec2.instance_response = {"Reservations": []}
    diagnostics = Ec2Diagnostics(ec2, "devsync-mcp-lab")

    result = diagnostics.get_instance_status("i-0123456789abcdef0")

    assert result["ok"] is False
    assert result["error"]["code"] == "LabInstanceNotFound"
    assert ec2.describe_status_calls == []
