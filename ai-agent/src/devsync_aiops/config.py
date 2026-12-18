from __future__ import annotations

import os
from dataclasses import dataclass


@dataclass(frozen=True)
class Settings:
    region: str = "ap-southeast-2"
    profile: str | None = "stack-of-dreams"
    resource_name_prefix: str = "devsync-aiops-lab"
    bedrock_model_id: str = "apac.amazon.nova-lite-v1:0"
    max_tool_rounds: int = 5

    @classmethod
    def from_env(cls) -> "Settings":
        profile = os.getenv("AWS_PROFILE", "stack-of-dreams").strip() or None
        prefix = os.getenv("RESOURCE_NAME_PREFIX", "devsync-aiops-lab").strip()
        if not prefix or "*" in prefix or "?" in prefix:
            raise ValueError("RESOURCE_NAME_PREFIX must be a non-empty literal prefix")
        rounds = int(os.getenv("BEDROCK_MAX_TOOL_ROUNDS", "5"))
        if not 1 <= rounds <= 8:
            raise ValueError("BEDROCK_MAX_TOOL_ROUNDS must be between 1 and 8")
        return cls(
            region=os.getenv("AWS_REGION", "ap-southeast-2"),
            profile=profile,
            resource_name_prefix=prefix,
            bedrock_model_id=os.getenv("BEDROCK_MODEL_ID", "apac.amazon.nova-lite-v1:0"),
            max_tool_rounds=rounds,
        )
