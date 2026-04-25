from app.core.gemini import generate
from app.schemas.voice import VoiceParseRequest, VoiceParseResponse
import json


VOICE_PARSE_PROMPT = """
You are a voice input parser for a rural problem-solving app.

The user spoke the following (raw speech-to-text):
"{transcript}"

Context: {context}

Extract structured constraints from this speech. Respond ONLY with valid JSON:
{{
  "structured_constraints": {{
    "cost": "<low | medium | high | null>",
    "electricity": "<available | limited | none | null>",
    "environment": "<urban | rural | remote | null>",
    "materials": ["<material1>", "<material2>"],
    "time_limit": "<days or null>"
  }},
  "summary": "<1 sentence summary of what the user described>",
  "confidence": "high" | "medium" | "low"
}}
"""


async def parse_voice_input(req: VoiceParseRequest) -> VoiceParseResponse:
    prompt = VOICE_PARSE_PROMPT.format(
        transcript=req.transcript,
        context=req.context or "problem_constraints",
    )
    raw = await generate(prompt)

    try:
        data = json.loads(raw)
    except Exception:
        data = {
            "structured_constraints": {"raw_text": req.transcript},
            "summary": req.transcript[:100],
            "confidence": "low",
        }

    return VoiceParseResponse(
        original_transcript=req.transcript,
        structured_constraints=data.get("structured_constraints", {}),
        summary=data.get("summary", ""),
        confidence=data.get("confidence", "low"),
    )
