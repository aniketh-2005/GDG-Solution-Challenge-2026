from pydantic import BaseModel
from typing import Optional


class VoiceParseRequest(BaseModel):
    transcript: str                    # raw speech-to-text string from Flutter
    context: Optional[str] = "problem_constraints"


class VoiceParseResponse(BaseModel):
    original_transcript: str
    structured_constraints: dict       # e.g. {"cost": "low", "electricity": "none"}
    summary: str
    confidence: str                    # "high" | "medium" | "low"
