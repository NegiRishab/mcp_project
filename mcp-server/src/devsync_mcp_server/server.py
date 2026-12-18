"""MCP server exposing read-only AWS diagnostic tools."""

from __future__ import annotations

from typing import Any

from mcp.server import MCPServer

from devsync_mcp_server.config import Settings
from devsync_mcp_server.diagnostics import Ec2Diagnostics


def create_server(diagnostics: Ec2Diagnostics | None = None) -> MCPServer:
    settings = Settings.from_env()

    if diagnostics is None:
        diagnostics = Ec2Diagnostics(
            resource_name_prefix=settings.resource_name_prefix,
            aws_region=settings.aws_region,
            aws_profile=settings.aws_profile,
        )

    server = MCPServer(
        "DevSync AWS Diagnostics",
        instructions=(
            "Read-only diagnostics for the DevSync AWS lab. "
            "Only inspect resources whose Name tag starts with the configured "
            "lab prefix. Never modify infrastructure or access secrets."
        ),
    )

    @server.tool()
    def list_lab_instances() -> dict[str, Any]:
        """List EC2 instances belonging to the configured DevSync lab."""
        return diagnostics.list_lab_instances()

    @server.tool()
    def get_instance_status(instance_id: str) -> dict[str, Any]:
        """Get EC2 state and AWS health checks for one lab instance ID."""
        return diagnostics.get_instance_status(instance_id)

    return server


mcp = create_server()


if __name__ == "__main__":
    mcp.run()
