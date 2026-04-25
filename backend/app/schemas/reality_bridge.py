from pydantic import BaseModel
from typing import Optional


class CaseStudyRequest(BaseModel):
    concept: str
    context: Optional[str] = None     # e.g. "rural India", "urban school"


class CaseStudyResponse(BaseModel):
    concept: str
    title: str
    real_world_application: str
    case_study: str
    key_takeaways: list[str]
