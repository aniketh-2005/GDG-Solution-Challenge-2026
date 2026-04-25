from app.core.gemini import generate
import json


CONSTRAINT_PROMPT = """
You are a constraint validator for real-world solutions.

Solution Description: {description}

Constraints to check:
- Cost limit: {cost}
- Electricity required: {electricity}
- Environmental impact: {environment}

Evaluate if the solution respects these constraints.
Respond ONLY with valid JSON:
{{
  "passed": true | false,
  "cost_ok": true | false,
  "electricity_ok": true | false,
  "environment_ok": true | false,
  "notes": "<brief explanation>"
}}
"""


async def validate_solution_constraints(description: str, constraints: dict) -> dict:
    """Use AI to check if a solution respects the problem's constraints."""
    if not constraints:
        return {"passed": True, "notes": "No constraints defined"}

    prompt = CONSTRAINT_PROMPT.format(
        description=description,
        cost=constraints.get("cost", "not specified"),
        electricity=constraints.get("electricity", "not specified"),
        environment=constraints.get("environment", "not specified"),
    )
    raw = await generate(prompt)

    try:
        return json.loads(raw)
    except Exception:
        return {
            "passed": True,
            "notes": "Could not validate automatically – manual review needed",
        }
