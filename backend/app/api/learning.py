from fastapi import APIRouter, Depends
from app.schemas.learning import EvaluateAnswerRequest, EvaluateAnswerResponse, LearningPathResponse
from app.services.learning_service import evaluate_answer, get_learning_path
from app.core.security import get_current_user

router = APIRouter(prefix="/learning", tags=["Learning"])


@router.post("/evaluate-answer", response_model=EvaluateAnswerResponse)
async def evaluate(req: EvaluateAnswerRequest, user: dict = Depends(get_current_user)):
    """
    Evaluate a student's answer using AI.

    Request:
        POST /learning/evaluate-answer
        {
          "concept": "photosynthesis",
          "question": "How do plants make food?",
          "user_answer": "Plants use sunlight and water to make food."
        }

    Response:
        {
          "understanding_level": "partial",
          "score": 65,
          "insight": "Good start! You missed CO2 as an input.",
          "next_topic": "Carbon cycle",
          "misconception": "Plants don't need CO2"
        }
    """
    return await evaluate_answer(req, user["uid"])


@router.get("/learning-path", response_model=LearningPathResponse)
async def learning_path(user: dict = Depends(get_current_user)):
    """
    Get the user's personalised learning path.

    Response:
        {
          "current_concept": "Root Cause Analysis",
          "completed": ["Introduction", "Problem Identification"],
          "next_concepts": ["Solution Design", "Prototyping"],
          "suggested_focus": "Solution Design"
        }
    """
    return await get_learning_path(user["uid"])
