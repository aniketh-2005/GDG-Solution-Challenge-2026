from fastapi import APIRouter, Depends
from app.schemas.voice import VoiceParseRequest, VoiceParseResponse
from app.services.voice_service import parse_voice_input
from app.core.security import get_current_user

router = APIRouter(prefix="/voice", tags=["Voice"])


@router.post("/parse", response_model=VoiceParseResponse)
async def voice_parse(req: VoiceParseRequest, user: dict = Depends(get_current_user)):
    """
    Convert a raw speech-to-text transcript into structured constraints.
    Flutter sends the transcript after using its built-in STT plugin.

    Request:
        POST /voice/parse
        {
          "transcript": "We need something cheap, no electricity, works in a remote area",
          "context": "problem_constraints"
        }

    Response:
        {
          "original_transcript": "We need something cheap...",
          "structured_constraints": {
            "cost": "low",
            "electricity": "none",
            "environment": "remote"
          },
          "summary": "User needs a low-cost, off-grid solution for a remote area.",
          "confidence": "high"
        }
    """
    return await parse_voice_input(req)
