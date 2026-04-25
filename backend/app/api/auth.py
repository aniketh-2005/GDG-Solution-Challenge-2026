from fastapi import APIRouter, Depends, HTTPException, status
from app.schemas.auth import UserRegisterRequest, UserProfileResponse
from app.core.security import get_current_user
from app.db.firestore_helpers import set_doc, get_doc
from app.services.impact_service import get_impact, _calculate_score
from datetime import datetime, timezone

router = APIRouter(prefix="/auth", tags=["Auth"])


@router.post("/register", response_model=UserProfileResponse, status_code=201)
async def register_user(req: UserRegisterRequest):
    existing = await get_doc(f"users/{req.uid}")
    if existing:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="User already registered")

    profile = {
        "uid": req.uid,
        "email": req.email,
        "name": req.name,
        "role": req.role,
        "impact_score": 0.0,
        "created_at": datetime.now(timezone.utc).isoformat(),
    }
    await set_doc(f"users/{req.uid}", profile)
    return UserProfileResponse(**profile)


@router.get("/me", response_model=UserProfileResponse)
async def get_me(user: dict = Depends(get_current_user)):
    """
    Return the authenticated user's profile with the REAL calculated impact score
    from the impact collection — never the stale cached value in users doc.
    """
    uid = user["uid"]

    # Always compute real score from impact counters
    impact_doc = await get_doc(f"impact/{uid}")
    real_score = _calculate_score(impact_doc) if impact_doc else 0.0

    # Keep users doc in sync so it's never stale
    if impact_doc and user.get("impact_score", -1) != real_score:
        await set_doc(f"users/{uid}", {**user, "impact_score": real_score})

    return UserProfileResponse(
        uid=uid,
        email=user.get("email", ""),
        name=user.get("name", ""),
        role=user.get("role", "student"),
        impact_score=real_score,
    )
