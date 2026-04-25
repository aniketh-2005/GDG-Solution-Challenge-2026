"""
RCLOS – Complete Working Flow Demo
===================================
Demonstrates the full user journey:
  User learns → API evaluates → Case study generated →
  User enters Reality Lab → Adds solution → Gets feedback → Impact score updated

Run with:  python flow_demo.py
(Uses httpx to call a locally running server on port 8000)
"""
import httpx
import json

BASE = "http://localhost:8000"
# Replace with a real Firebase ID token when testing against live Firebase
TOKEN = "YOUR_FIREBASE_ID_TOKEN"
HEADERS = {"Authorization": f"Bearer {TOKEN}", "Content-Type": "application/json"}


def pretty(label: str, data: dict):
    print(f"\n{'='*60}")
    print(f"  {label}")
    print('='*60)
    print(json.dumps(data, indent=2))


def run():
    with httpx.Client(base_url=BASE, headers=HEADERS, timeout=30) as client:

        # ── STEP 1: Register user ─────────────────────────────────────────────
        r = client.post("/auth/register", json={
            "uid": "demo_uid_001",
            "email": "ravi@example.com",
            "name": "Ravi Kumar",
            "role": "student",
        })
        pretty("STEP 1 – Register User", r.json())

        # ── STEP 2: Evaluate answer (AI Learning) ─────────────────────────────
        r = client.post("/learning/evaluate-answer", json={
            "concept": "solar energy",
            "question": "How does a solar panel generate electricity?",
            "user_answer": "Solar panels use sunlight to make electricity using special cells.",
        })
        pretty("STEP 2 – Evaluate Answer", r.json())

        # ── STEP 3: Generate case study (Reality Bridge) ──────────────────────
        r = client.post("/reality-bridge/generate-case-study", json={
            "concept": "solar energy",
            "context": "rural village in Rajasthan",
        })
        pretty("STEP 3 – Generate Case Study", r.json())

        # ── STEP 4: Parse voice input ─────────────────────────────────────────
        r = client.post("/voice/parse", json={
            "transcript": "We need something very cheap, no electricity needed, works in remote area",
            "context": "problem_constraints",
        })
        voice_data = r.json()
        pretty("STEP 4 – Parse Voice Input", voice_data)

        # ── STEP 5: Create a problem (Reality Lab) ────────────────────────────
        r = client.post("/lab/problem", json={
            "title": "No solar lighting in our school",
            "description": "Our school has no electricity. Students can't study at night.",
            "domain": "education",
            "constraints": voice_data.get("structured_constraints", {
                "cost": "low", "electricity": "none", "environment": "rural"
            }),
            "location": "Barmer, Rajasthan",
        })
        problem = r.json()
        pretty("STEP 5 – Create Problem", problem)

        # ── STEP 6: Submit a solution ─────────────────────────────────────────
        r = client.post("/lab/solution", json={
            "problem_id": problem["id"],
            "description": "Install small solar lanterns charged during the day.",
            "approach": "Crowdfunded solar lantern kits distributed to students",
            "resources_used": ["solar lantern kit", "community donation"],
        })
        solution = r.json()
        pretty("STEP 6 – Submit Solution", solution)

        # ── STEP 7: Submit feedback ───────────────────────────────────────────
        r = client.post("/lab/feedback", json={
            "solution_id": solution["id"],
            "rating": 5,
            "comment": "This is exactly what we need! Very practical.",
        })
        pretty("STEP 7 – Submit Feedback", r.json())

        # ── STEP 8: Check impact score ────────────────────────────────────────
        r = client.get("/impact/demo_uid_001")
        pretty("STEP 8 – Impact Score", r.json())

        # ── STEP 9: Get learning path ─────────────────────────────────────────
        r = client.get("/learning/learning-path")
        pretty("STEP 9 – Learning Path", r.json())

        print("\n✅ Full RCLOS flow completed successfully!\n")


if __name__ == "__main__":
    run()
