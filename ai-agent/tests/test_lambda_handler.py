import json

from devsync_aiops import lambda_handler


class FakeSns:
    def __init__(self):
        self.published = None

    def publish(self, **kwargs):
        self.published = kwargs
        return {"MessageId": "test-message"}


class FakeSession:
    def __init__(self):
        self.sns = FakeSns()

    def client(self, name):
        if name == "sns":
            return self.sns
        return object()


class FakeInvestigator:
    def __init__(self, *args, **kwargs):
        pass

    def investigate(self, prompt):
        assert "High CPU" in prompt
        return {
            "report": {"title": "High CPU", "severity": "high", "summary": "CPU is elevated"},
            "tool_calls": 2,
            "model_id": "test-model",
        }


def test_alarm_event_publishes_incident_report(monkeypatch):
    session = FakeSession()
    monkeypatch.setenv("RESOURCE_NAME_PREFIX", "devsync-aiops-lab")
    monkeypatch.setenv("BEDROCK_MODEL_ID", "test-model")
    monkeypatch.setenv("SNS_TOPIC_ARN", "arn:aws:sns:region:account:topic")
    monkeypatch.setattr(lambda_handler.boto3, "Session", lambda **kwargs: session)
    monkeypatch.setattr(lambda_handler, "AwsDiagnostics", lambda *args, **kwargs: object())
    monkeypatch.setattr(lambda_handler, "BedrockInvestigator", FakeInvestigator)

    result = lambda_handler.handler({
        "time": "2026-12-18T10:00:00Z",
        "detail": {
            "alarmName": "devsync-aiops-lab-app-cpu",
            "state": {"value": "ALARM", "reason": "High CPU"},
        },
    }, None)

    assert result["status"] == "published"
    assert session.sns.published["TopicArn"] == "arn:aws:sns:region:account:topic"
    body = json.loads(session.sns.published["Message"])
    assert body["incident_report"]["severity"] == "high"
