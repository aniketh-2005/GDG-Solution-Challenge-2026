from pydantic import BaseModel
from typing import Optional


class ImpactResponse(BaseModel):
    user_id: str
    impact_score: float
    total_solutions: int
    validated_solutions: int
    problems_created: int
    feedbacks_given: int
    badge: str                         # "Beginner" | "Contributor" | "Innovator" | "Champion"
    breakdown: dict                    # score components
