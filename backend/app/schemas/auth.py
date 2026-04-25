from pydantic import BaseModel, EmailStr
from typing import Literal


class UserRegisterRequest(BaseModel):
    uid: str
    email: EmailStr
    name: str
    role: Literal["student", "rural_user", "hybrid"] = "student"


class UserProfileResponse(BaseModel):
    uid: str
    email: str
    name: str
    role: str
    impact_score: float = 0.0
