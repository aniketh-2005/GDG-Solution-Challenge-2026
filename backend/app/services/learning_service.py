from app.core.gemini import generate
from app.schemas.learning import EvaluateAnswerRequest, EvaluateAnswerResponse, LearningPathResponse
from app.db.firestore_helpers import get_doc, set_doc, update_doc
import json


UNDERSTANDING_PROMPT = """
You are an educational AI evaluating a student's answer.

Concept: {concept}
Question: {question}
Student's Answer: {user_answer}

Respond ONLY with valid JSON (no markdown, no extra text):
{{
  "understanding_level": "strong" | "partial" | "weak",
  "score": <integer 0-100>,
  "insight": "<brief feedback in 1-2 sentences>",
  "next_topic": "<recommended next concept to study>",
  "misconception": "<specific misconception if any, else null>"
}}
"""


async def evaluate_answer(req: EvaluateAnswerRequest, uid: str) -> EvaluateAnswerResponse:
    prompt = UNDERSTANDING_PROMPT.format(
        concept=req.concept,
        question=req.question,
        user_answer=req.user_answer,
    )
    raw = await generate(prompt)

    # Parse AI JSON safely
    try:
        data = json.loads(raw)
    except Exception:
        # Fallback if AI returns non-JSON
        data = {
            "understanding_level": "partial",
            "score": 50,
            "insight": raw[:200],
            "next_topic": req.concept,
            "misconception": None,
        }

    # Persist progress to Firestore
    progress_ref = f"learning_progress/{uid}_{req.concept}"
    await set_doc(progress_ref, {
        "uid": uid,
        "concept": req.concept,
        "score": data.get("score", 50),
        "understanding_level": data.get("understanding_level", "partial"),
        "last_evaluated": _now(),
    })

    return EvaluateAnswerResponse(**data)


async def get_learning_path(uid: str) -> LearningPathResponse:
    """Return a simple recommended learning path based on progress."""
    from app.db.firestore_helpers import query_collection

    records = await query_collection("learning_progress", filters=[("uid", "==", uid)])
    completed = [r["concept"] for r in records if r.get("understanding_level") == "strong"]
    weak = [r["concept"] for r in records if r.get("understanding_level") == "weak"]
    current = weak[0] if weak else (records[-1]["concept"] if records else "Introduction")

    # Simple static curriculum – extend with AI-driven graph later
    curriculum = [
        "Introduction", "Problem Identification", "Root Cause Analysis",
        "Solution Design", "Prototyping", "Testing", "Impact Measurement",
    ]
    done_set = set(completed)
    next_concepts = [c for c in curriculum if c not in done_set][:3]

    return LearningPathResponse(
        current_concept=current,
        completed=completed,
        next_concepts=next_concepts,
        suggested_focus=next_concepts[0] if next_concepts else "Review completed topics",
    )


def _now() -> str:
    from datetime import datetime, timezone
    return datetime.now(timezone.utc).isoformat()
