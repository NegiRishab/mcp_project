"""Environment-backed configuration for the local MCP server."""

from dataclasses import dataclass
import os


@dataclass(frozen=True)
class Settings:
    aws_region: str = "ap-southeast-2"
    aws_profile: str | None = "stack-of-dreams"
    resource_name_prefix: str = "devsync-mcp-lab"

    @classmethod
    def from_env(cls) -> "Settings":
        profile = os.getenv("AWS_PROFILE", "stack-of-dreams").strip()
        prefix = os.getenv(
            "MCP_RESOURCE_NAME_PREFIX", "devsync-mcp-lab"
        ).strip()
        if not prefix or "*" in prefix or "?" in prefix:
            raise ValueError(
                "MCP_RESOURCE_NAME_PREFIX must be a non-empty literal prefix "
                "without wildcard characters."
            )

        return cls(
            aws_region=os.getenv("AWS_REGION", "ap-southeast-2").strip(),
            aws_profile=profile or None,
            resource_name_prefix=prefix,
        )
