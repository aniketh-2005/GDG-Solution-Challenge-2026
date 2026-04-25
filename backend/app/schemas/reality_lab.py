from pydantic import BaseModel
from typing import Optional, Literal
from datetime import datetime


# ── Problem ──────────────────────────────────────────────────────────────────

class ProblemCreateRequest(BaseModel):
    title: str
    description: str
    domain: str                        # e.g. "agriculture", "health", "education"
    constraints: Optional[dict] = {}   # cost, electricity, environment limits
    location: Optional[str] = None


class ProblemResponse(BaseModel):
    id: str
    title: str
    description: str
    domain: str
    constraints: dict
    location: Optional[str]
    created_by: str
    created_at: str
    solution_count: int = 0


# ── Solution ──────────────────────────────────────────────────────────────────

class SolutionCreateRequest(BaseModel):
    problem_id: str
    description: str
    approach: str
    resources_used: Optional[list[str]] = []


class SolutionResponse(BaseModel):
    id: str
    problem_id: str
    description: str
    approach: str
    resources_used: list[str]
    submitted_by: str
    submitted_at: str
    validation_status: Literal["pending", "validated", "rejected"] = "pending"
    constraint_check: Optional[dict] = None


# ── Feedback ──────────────────────────────────────────────────────────────────

class FeedbackCreateRequest(BaseModel):
    solution_id: str
    rating: int                        # 1-5
    comment: Optional[str] = None
    voice_url: Optional[str] = None    # Firebase Storage URL for voice note
