from fastapi import APIRouter, Depends, HTTPException, Query
from app.schemas.reality_lab import (
    ProblemCreateRequest, ProblemResponse,
    SolutionCreateRequest, SolutionResponse,
    FeedbackCreateRequest,
)
from app.services.reality_lab_service import (
    create_problem, list_problems, get_problem,
    submit_solution, submit_feedback,
)
from app.core.security import get_current_user

router = APIRouter(prefix="/lab", tags=["Reality Lab"])


# ── Problems ──────────────────────────────────────────────────────────────────

@router.post("/problem", response_model=ProblemResponse, status_code=201)
async def add_problem(req: ProblemCreateRequest, user: dict = Depends(get_current_user)):
    """
    Create a new real-world problem.

    Request:
        POST /lab/problem
        {
          "title": "No clean water in our village",
          "description": "We walk 5km daily to fetch water.",
          "domain": "health",
          "constraints": {"cost": "low", "electricity": "none"},
          "location": "Barmer, Rajasthan"
        }
    """
    return await create_problem(req, user["uid"])


@router.get("/problems", response_model=list[ProblemResponse])
async def problems(
    domain: str | None = Query(None, description="Filter by domain"),
    limit: int = Query(20, le=50),
    user: dict = Depends(get_current_user),
):
    """
    List problems. Optionally filter by domain.

    Response: Array of ProblemResponse objects (max 50).
    """
    return await list_problems(domain=domain, limit=limit)


@router.get("/problem/{problem_id}", response_model=ProblemResponse)
async def fetch_problem(problem_id: str, user: dict = Depends(get_current_user)):
    problem = await get_problem(problem_id)
    if not problem:
        raise HTTPException(status_code=404, detail="Problem not found")
    return problem


# ── Solutions ─────────────────────────────────────────────────────────────────

@router.post("/solution", response_model=SolutionResponse, status_code=201)
async def add_solution(req: SolutionCreateRequest, user: dict = Depends(get_current_user)):
    """
    Submit a solution to a problem. Automatically validates against constraints.

    Request:
        POST /lab/solution
        {
          "problem_id": "abc-123",
          "description": "Install a hand pump near the school.",
          "approach": "Community-funded borewell",
          "resources_used": ["borewell kit", "community labor"]
        }
    """
    return await submit_solution(req, user["uid"])


# ── Feedback ──────────────────────────────────────────────────────────────────

@router.post("/feedback", status_code=201)
async def add_feedback(req: FeedbackCreateRequest, user: dict = Depends(get_current_user)):
    """
    Submit feedback (text or voice) on a solution.

    Request:
        POST /lab/feedback
        {
          "solution_id": "sol-xyz",
          "rating": 4,
          "comment": "Great idea but needs funding plan.",
          "voice_url": "https://storage.googleapis.com/..."
        }
    """
    return await submit_feedback(req, user["uid"])
