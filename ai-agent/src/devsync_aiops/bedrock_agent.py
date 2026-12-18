from __future__ import annotations

import json
from typing import Any

SYSTEM_PROMPT = """You are a cautious AWS DevOps incident investigator for the DevSync lab.
Use read-only diagnostic tools to gather evidence before drawing conclusions.
Never invent metrics, events, resource states, or log entries. Separate observed facts from
hypotheses. If evidence is insufficient, say so. Do not recommend destructive or mutating actions.
Return one JSON object with keys: title, severity (critical/high/medium/low/unknown), summary,
impact, observed_facts (array), likely_causes (array of objects containing cause, confidence
0-1, supporting_evidence), recommended_checks (array), unknowns (array). Be concise.
"""

def _tool(name: str, description: str, properties: dict, required: list[str] | None = None) -> dict:
    schema = {"type": "object", "properties": properties, "additionalProperties": False}
    if required:
        schema["required"] = required
    return {"toolSpec": {"name": name, "description": description, "inputSchema": {"json": schema}}}

TOOL_SPECS = [
    _tool("list_lab_instances", "List EC2 instances in the lab by Name tag prefix.",
          {"limit": {"type": "integer", "minimum": 1, "maximum": 50}}),
    _tool("get_instance_health", "Get state and EC2 health checks for one lab instance.",
          {"instance_id": {"type": "string"}}, ["instance_id"]),
    _tool("get_ec2_metrics", "Get CPU, network and status-check metrics for a lab instance over 1-6 hours.",
          {"instance_id": {"type": "string"}, "hours": {"type": "integer", "minimum": 1, "maximum": 6}},
          ["instance_id"]),
    _tool("list_active_alarms", "List CloudWatch alarms currently in ALARM state.",
          {"limit": {"type": "integer", "minimum": 1, "maximum": 50}}),
    _tool("get_load_balancer_target_health", "Find lab ALBs by Name tag and return target health.", {}),
    _tool("get_rds_health", "List safe status metadata for lab RDS instances.",
          {"limit": {"type": "integer", "minimum": 1, "maximum": 20}}),
    _tool("get_rds_metrics", "Get CPU, free memory, free storage and connection metrics for a lab RDS instance over 1-6 hours.",
          {"identifier": {"type": "string"}, "hours": {"type": "integer", "minimum": 1, "maximum": 6}},
          ["identifier"]),
]


class BedrockInvestigator:
    def __init__(self, bedrock_client: Any, diagnostics: Any, model_id: str, max_rounds: int = 5):
        self.client = bedrock_client
        self.model_id = model_id
        self.max_rounds = max(1, min(max_rounds, 8))
        self.tools = {
            "list_lab_instances": diagnostics.list_lab_instances,
            "get_instance_health": diagnostics.get_instance_health,
            "get_ec2_metrics": diagnostics.get_ec2_metrics,
            "list_active_alarms": diagnostics.list_active_alarms,
            "get_load_balancer_target_health": diagnostics.get_load_balancer_target_health,
            "get_rds_health": diagnostics.get_rds_health,
            "get_rds_metrics": diagnostics.get_rds_metrics,
        }

    def investigate(self, prompt: str) -> dict[str, Any]:
        if not isinstance(prompt, str) or not prompt.strip() or len(prompt) > 4000:
            raise ValueError("prompt must contain 1-4000 characters")
        messages = [{"role": "user", "content": [{"text": prompt.strip()}]}]
        tool_calls = 0
        for _ in range(self.max_rounds):
            response = self.client.converse(
                modelId=self.model_id,
                system=[{"text": SYSTEM_PROMPT}],
                messages=messages,
                inferenceConfig={"maxTokens": 1800, "temperature": 0.1},
                toolConfig={"tools": TOOL_SPECS},
            )
            message = response["output"]["message"]
            messages.append(message)
            if response.get("stopReason") != "tool_use":
                text = "\n".join(
                    block["text"] for block in message.get("content", []) if "text" in block
                )
                return {"report": _parse_report(text), "tool_calls": tool_calls,
                        "model_id": self.model_id}
            results = []
            for block in message.get("content", []):
                call = block.get("toolUse")
                if not call:
                    continue
                name = call.get("name")
                try:
                    if name not in self.tools:
                        raise ValueError("Tool is not allowed")
                    args = call.get("input", {})
                    if not isinstance(args, dict):
                        raise ValueError("Tool input must be an object")
                    result = self.tools[name](**args)
                    status = "error" if isinstance(result, dict) and "error" in result else "success"
                except (TypeError, ValueError) as exc:
                    result, status = {"error": str(exc)}, "error"
                except Exception as exc:
                    result, status = {"error": f"Diagnostic failed: {type(exc).__name__}"}, "error"
                results.append({"toolResult": {
                    "toolUseId": call["toolUseId"], "content": [{"json": result}], "status": status
                }})
                tool_calls += 1
            if not results:
                break
            messages.append({"role": "user", "content": results})
        return {
            "report": {
                "title": "Investigation limit reached", "severity": "unknown",
                "summary": "The model reached the configured tool-call limit before completing its report.",
                "impact": "Unknown", "observed_facts": [], "likely_causes": [],
                "recommended_checks": ["Run a narrower investigation prompt."],
                "unknowns": ["The model did not return a completed report."],
            },
            "tool_calls": tool_calls, "model_id": self.model_id,
        }


def _parse_report(text: str) -> dict[str, Any]:
    cleaned = text.strip()
    if cleaned.startswith("\x60\x60\x60"):
        cleaned = cleaned.split("\n", 1)[-1].rsplit("\x60\x60\x60", 1)[0].strip()
    try:
        data = json.loads(cleaned)
        if not isinstance(data, dict):
            raise ValueError("Report is not a JSON object")
        return data
    except (json.JSONDecodeError, ValueError):
        return {
            "title": "DevSync incident investigation", "severity": "unknown",
            "summary": cleaned or "The model returned an empty response.",
            "impact": "Not established from available evidence.", "observed_facts": [],
            "likely_causes": [], "recommended_checks": [],
            "unknowns": ["The model response was not valid structured JSON."], "raw_text": cleaned,
        }
