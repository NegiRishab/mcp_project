# AI investigation agent

## Goal

Use Amazon Bedrock to analyze operational evidence retrieved by a Python application using Boto3. The application, not the model, owns AWS credentials and executes a strict allowlist of read-only diagnostic functions.

## Responsibilities

- Accept an incident trigger or an operator-requested investigation.
- Gather relevant CloudWatch alarms, EC2 status, metrics, ALB target health, and selected application log events.
- Send bounded, structured evidence to the selected Amazon Bedrock model.
- Distinguish observed facts from hypotheses and state confidence/unknowns.
- Produce a consistent incident report with severity, impact, likely cause, evidence, and recommended next checks.
- Never perform infrastructure mutations in the initial version.

Implementation begins after the monitoring requirements and diagnostic tool contracts are agreed. See [the Bedrock foundation](../docs/bedrock-agent-foundation.md).
