from fastapi import APIRouter, Depends
from app.schemas.reality_bridge import CaseStudyRequest, CaseStudyResponse
from app.services.reality_bridge_service import generate_case_study
from app.core.security import get_current_user

router = APIRouter(prefix="/reality-bridge", tags=["Reality Bridge"])


@router.post("/generate-case-study", response_model=CaseStudyResponse)
async def case_study(req: CaseStudyRequest, user: dict = Depends(get_current_user)):
    """
    Generate a real-world case study for a given concept.

    Request:
        POST /reality-bridge/generate-case-study
        {
          "concept": "solar energy",
          "context": "rural village in Rajasthan"
        }

    Response:
        {
          "concept": "solar energy",
          "title": "Lighting Up Barmer Village",
          "real_world_application": "Solar panels provide off-grid electricity to remote areas.",
          "case_study": "In 2022, a village in Barmer...",
          "key_takeaways": ["Solar is cost-effective long-term", ...]
        }
    """
    return await generate_case_study(req)
