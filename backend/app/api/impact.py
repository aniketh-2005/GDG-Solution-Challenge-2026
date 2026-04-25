from fastapi import APIRouter, Depends, HTTPException
from app.schemas.impact import ImpactResponse
from app.services.impact_service import get_impact
from app.core.security import get_current_user

router = APIRouter(prefix="/impact", tags=["Impact"])


@router.get("/{user_id}", response_model=ImpactResponse)
async def impact(user_id: str, user: dict = Depends(get_current_user)):
    """
    Get the real-world impact score for a user.
    Any authenticated user can view any profile (leaderboard-friendly).

    Response:
        {
          "user_id": "uid_abc",
          "impact_score": 87.0,
          "total_solutions": 5,
          "validated_solutions": 3,
          "problems_created": 2,
          "feedbacks_given": 6,
          "badge": "Contributor",
          "breakdown": {
            "solutions_submitted": 50,
            "solutions_validated": 60,
            "problems_created": 10,
            "feedbacks_given": 12
          }
        }
    """
    result = await get_impact(user_id)
    if not result:
        raise HTTPException(status_code=404, detail="User impact data not found")
    return result
