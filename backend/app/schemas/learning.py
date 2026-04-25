from pydantic import BaseModel
from typing import Optional


class EvaluateAnswerRequest(BaseModel):
    concept: str
    question: str
    user_answer: str


class EvaluateAnswerResponse(BaseModel):
    understanding_level: str          # "strong" | "partial" | "weak"
    score: int                        # 0-100
    insight: str                      # AI feedback
    next_topic: str                   # recommended next concept
    misconception: Optional[str] = None


class LearningPathResponse(BaseModel):
    current_concept: str
    completed: list[str]
    next_concepts: list[str]
    suggested_focus: str
