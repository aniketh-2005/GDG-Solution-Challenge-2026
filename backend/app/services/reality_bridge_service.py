from app.core.gemini import generate
from app.schemas.reality_bridge import CaseStudyRequest, CaseStudyResponse
import json


CASE_STUDY_PROMPT = """
You are an educational content creator bridging academic concepts to real-world problems.

Concept: {concept}
Context/Region: {context}

Generate a real-world case study. Respond ONLY with valid JSON:
{{
  "title": "<engaging case study title>",
  "real_world_application": "<1 sentence: how this concept applies in the real world>",
  "case_study": "<3-4 sentence story of a real problem solved using this concept>",
  "key_takeaways": ["<takeaway 1>", "<takeaway 2>", "<takeaway 3>"]
}}
"""


async def generate_case_study(req: CaseStudyRequest) -> CaseStudyResponse:
    prompt = CASE_STUDY_PROMPT.format(
        concept=req.concept,
        context=req.context or "general",
    )
    raw = await generate(prompt)

    try:
        data = json.loads(raw)
    except Exception:
        data = {
            "title": f"{req.concept} in Action",
            "real_world_application": f"{req.concept} is used to solve everyday problems.",
            "case_study": raw[:300],
            "key_takeaways": ["Understand the concept", "Apply it locally", "Measure impact"],
        }

    return CaseStudyResponse(concept=req.concept, **data)
