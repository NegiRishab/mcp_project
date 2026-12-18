from __future__ import annotations

import json
import os
from typing import Any

import boto3

from .bedrock_agent import BedrockInvestigator
from .diagnostics import AwsDiagnostics


def handler(event: dict[str, Any], context: Any) -> dict[str, Any]:
    """Investigate a CloudWatch ALARM transition and publish a concise SNS report."""
    region = os.environ.get("AWS_REGION", "ap-southeast-2")
    prefix = os.environ["RESOURCE_NAME_PREFIX"]
    model_id = os.environ["BEDROCK_MODEL_ID"]
    topic_arn = os.environ["SNS_TOPIC_ARN"]
    max_rounds = int(os.environ.get("BEDROCK_MAX_TOOL_ROUNDS", "5"))

    detail = event.get("detail", {})
    alarm_name = detail.get("alarmName", "Unknown alarm")
    state = detail.get("state", {})
    reason = state.get("reason", "No state reason supplied")
    timestamp = event.get("time", "Unknown time")

    session = boto3.Session(region_name=region)
    diagnostics = AwsDiagnostics(session, prefix=prefix)
    bedrock = session.client("bedrock-runtime")
    investigator = BedrockInvestigator(bedrock, diagnostics, model_id, max_rounds)
    prompt = (
        f"Investigate this CloudWatch alarm transition for the DevSync lab. "
        f"Alarm: {alarm_name}. State: ALARM. Reason: {reason}. Event time: {timestamp}. "
        "Gather the relevant current evidence and return a structured incident report. "
        "Clearly distinguish the alarm's reported reason from independently verified facts."
    )

    try:
        result = investigator.investigate(prompt)
        report = result["report"]
        message = json.dumps({
            "alarm_name": alarm_name,
            "event_time": timestamp,
            "model_id": result.get("model_id"),
            "tool_calls": result.get("tool_calls"),
            "incident_report": report,
        }, indent=2, default=str)
        subject = f"DevSync incident: {alarm_name}"[:100]
        status = "published"
    except Exception as exc:
        message = json.dumps({
            "alarm_name": alarm_name,
            "event_time": timestamp,
            "investigation_error": type(exc).__name__,
            "message": "Automatic investigation failed; inspect the Lambda log group.",
        }, indent=2)
        subject = f"DevSync investigation failed: {alarm_name}"[:100]
        status = "investigation_failed"

    session.client("sns").publish(TopicArn=topic_arn, Subject=subject, Message=message)
    return {"status": status, "alarm_name": alarm_name}
