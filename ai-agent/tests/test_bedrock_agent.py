from devsync_aiops.bedrock_agent import BedrockInvestigator


class Diagnostics:
    def list_lab_instances(self, **kwargs):
        return {"count": 0, "instances": []}


class Bedrock:
    def converse(self, **kwargs):
        return {
            "stopReason": "end_turn",
            "output": {"message": {"content": [{
                "text": '{"title":"Test","severity":"low","summary":"No active lab instances",'
                        '"impact":"None","observed_facts":[],"likely_causes":[],'
                        '"recommended_checks":[],"unknowns":[]}'
            }]}},
        }


def test_agent_returns_structured_report():
    result = BedrockInvestigator(Bedrock(), Diagnostics(), "test-model").investigate("Check the lab")
    assert result["report"]["title"] == "Test"
    assert result["tool_calls"] == 0


def test_empty_prompt_is_rejected():
    import pytest
    agent = BedrockInvestigator(Bedrock(), Diagnostics(), "test-model")
    with pytest.raises(ValueError):
        agent.investigate(" ")
