from app.db.firestore_helpers import get_doc, set_doc, update_doc
from app.schemas.impact import ImpactResponse
from datetime import datetime, timezone


BADGE_THRESHOLDS = {
    "Champion": 200,
    "Innovator": 100,
    "Contributor": 40,
    "Beginner": 0,
}


def _compute_badge(score: float) -> str:
    for badge, threshold in BADGE_THRESHOLDS.items():
        if score >= threshold:
            return badge
    return "Beginner"


def _now() -> str:
    return datetime.now(timezone.utc).isoformat()


async def get_impact(user_id: str) -> ImpactResponse:
    doc = await get_doc(f"impact/{user_id}")
    if not doc:
        doc = _empty_impact(user_id)

    score = _calculate_score(doc)
    badge = _compute_badge(score)

    return ImpactResponse(
        user_id=user_id,
        impact_score=score,
        total_solutions=doc.get("solutions_submitted", 0),
        validated_solutions=doc.get("solutions_validated", 0),
        problems_created=doc.get("problems_created", 0),
        feedbacks_given=doc.get("feedbacks_given", 0),
        badge=badge,
        breakdown={
            "solutions_submitted": doc.get("solutions_submitted", 0) * 10,
            "solutions_validated": doc.get("solutions_validated", 0) * 20,
            "problems_created": doc.get("problems_created", 0) * 5,
            "feedbacks_given": doc.get("feedbacks_given", 0) * 2,
        },
    )


async def increment_impact(uid: str, field: str, points: int):
    """Increment an impact counter and sync the calculated score back to users doc."""
    doc = await get_doc(f"impact/{uid}")
    if not doc:
        doc = _empty_impact(uid)

    doc[field] = doc.get(field, 0) + 1
    doc["last_updated"] = _now()
    await set_doc(f"impact/{uid}", doc)

    # Keep users.impact_score in sync with the real calculated value
    real_score = _calculate_score(doc)
    user_doc = await get_doc(f"users/{uid}")
    if user_doc:
        await set_doc(f"users/{uid}", {**user_doc, "impact_score": real_score})


def _calculate_score(doc: dict) -> float:
    return (
        doc.get("solutions_submitted", 0) * 10
        + doc.get("solutions_validated", 0) * 20
        + doc.get("problems_created", 0) * 5
        + doc.get("feedbacks_given", 0) * 2
    )


def _empty_impact(uid: str) -> dict:
    return {
        "uid": uid,
        "solutions_submitted": 0,
        "solutions_validated": 0,
        "problems_created": 0,
        "feedbacks_given": 0,
        "last_updated": _now(),
    }
