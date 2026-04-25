from app.db.firestore_helpers import set_doc, get_doc, query_collection, update_doc
from app.schemas.reality_lab import (
    ProblemCreateRequest, ProblemResponse,
    SolutionCreateRequest, SolutionResponse,
    FeedbackCreateRequest,
)
from app.services.constraint_service import validate_solution_constraints
from app.services.impact_service import increment_impact
import uuid
from datetime import datetime, timezone


def _now() -> str:
    return datetime.now(timezone.utc).isoformat()


# ── Problems ──────────────────────────────────────────────────────────────────

async def create_problem(req: ProblemCreateRequest, uid: str) -> ProblemResponse:
    pid = str(uuid.uuid4())
    doc = {
        "id": pid,
        "title": req.title,
        "description": req.description,
        "domain": req.domain,
        "constraints": req.constraints or {},
        "location": req.location,
        "created_by": uid,
        "created_at": _now(),
        "solution_count": 0,
    }
    await set_doc(f"problems/{pid}", doc)
    await increment_impact(uid, "problems_created", 5)
    return ProblemResponse(**doc)


async def list_problems(domain: str | None = None, limit: int = 20) -> list[ProblemResponse]:
    filters = [("domain", "==", domain)] if domain else []
    docs = await query_collection("problems", filters=filters, limit=limit)
    return [ProblemResponse(**d) for d in docs]


async def get_problem(problem_id: str) -> ProblemResponse:
    doc = await get_doc(f"problems/{problem_id}")
    if not doc:
        return None
    return ProblemResponse(**doc)


# ── Solutions ─────────────────────────────────────────────────────────────────

async def submit_solution(req: SolutionCreateRequest, uid: str) -> SolutionResponse:
    # Fetch problem constraints
    problem = await get_doc(f"problems/{req.problem_id}")
    constraints = problem.get("constraints", {}) if problem else {}

    # Validate against constraints
    constraint_check = await validate_solution_constraints(req.description, constraints)

    sid = str(uuid.uuid4())
    doc = {
        "id": sid,
        "problem_id": req.problem_id,
        "description": req.description,
        "approach": req.approach,
        "resources_used": req.resources_used or [],
        "submitted_by": uid,
        "submitted_at": _now(),
        "validation_status": "validated" if constraint_check.get("passed") else "pending",
        "constraint_check": constraint_check,
    }
    await set_doc(f"solutions/{sid}", doc)

    # Update problem solution count
    if problem:
        await update_doc(f"problems/{req.problem_id}", {
            "solution_count": (problem.get("solution_count", 0) + 1)
        })

    await increment_impact(uid, "solutions_submitted", 10)
    return SolutionResponse(**doc)


# ── Feedback ──────────────────────────────────────────────────────────────────

async def submit_feedback(req: FeedbackCreateRequest, uid: str) -> dict:
    fid = str(uuid.uuid4())
    doc = {
        "id": fid,
        "solution_id": req.solution_id,
        "rating": req.rating,
        "comment": req.comment,
        "voice_url": req.voice_url,
        "submitted_by": uid,
        "submitted_at": _now(),
    }
    await set_doc(f"feedback/{fid}", doc)
    await increment_impact(uid, "feedbacks_given", 2)
    return {"id": fid, "message": "Feedback submitted successfully"}
