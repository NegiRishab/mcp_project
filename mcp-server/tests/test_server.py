import asyncio

from mcp import Client

from devsync_mcp_server.diagnostics import Ec2Diagnostics
from devsync_mcp_server.server import create_server


class FakeEc2:
    def describe_instances(self, **kwargs):
        if "InstanceIds" in kwargs:
            return {
                "Reservations": [
                    {
                        "Instances": [
                            {
                                "InstanceId": "i-0123456789abcdef0",
                                "InstanceType": "t3.small",
                                "PrivateIpAddress": "10.50.11.245",
                                "Placement": {"AvailabilityZone": "ap-southeast-2a"},
                                "State": {"Name": "running"},
                                "Tags": [
                                    {
                                        "Key": "Name",
                                        "Value": "devsync-mcp-lab-mongo-redis",
                                    }
                                ],
                            }
                        ]
                    }
                ]
            }
        return {"Reservations": []}

    def describe_instance_status(self, **kwargs):
        return {"InstanceStatuses": []}


def test_mcp_server_discovers_and_calls_read_only_tools():
    diagnostics = Ec2Diagnostics(FakeEc2(), "devsync-mcp-lab")
    server = create_server(diagnostics)

    async def exercise_server():
        async with Client(server) as client:
            tool_result = await client.list_tools()
            tool_names = {tool.name for tool in tool_result.tools}

            assert tool_names == {"list_lab_instances", "get_instance_status"}

            result = await client.call_tool("list_lab_instances", {})
            assert result.structured_content == {
                "ok": True,
                "count": 0,
                "instances": [],
            }

    asyncio.run(exercise_server())
