from __future__ import annotations

import argparse
import json
from pathlib import Path

import boto3

from .bedrock_agent import BedrockInvestigator
from .config import Settings
from .diagnostics import AwsDiagnostics


def build_investigator(settings: Settings) -> BedrockInvestigator:
    session = boto3.Session(profile_name=settings.profile, region_name=settings.region)
    diagnostics = AwsDiagnostics(session, prefix=settings.resource_name_prefix)
    bedrock = session.client("bedrock-runtime")
    return BedrockInvestigator(
        bedrock, diagnostics, settings.bedrock_model_id, settings.max_tool_rounds
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Investigate DevSync AWS incidents with Bedrock")
    parser.add_argument("prompt", help="Incident or operational question to investigate")
    parser.add_argument("--output", help="Optional path to write the JSON report")
    args = parser.parse_args()
    settings = Settings.from_env()
    result = build_investigator(settings).investigate(args.prompt)
    rendered = json.dumps(result, indent=2, default=str)
    print(rendered)
    if args.output:
        path = Path(args.output)
        path.write_text(rendered + "\n", encoding="utf-8")
        print(f"Report saved to {path}")


if __name__ == "__main__":
    main()
