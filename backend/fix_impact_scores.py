"""
One-time script to fix stale impact_score values in the users collection.
Recalculates every user's score from their impact counters and updates users doc.

Run: python fix_impact_scores.py
"""
import firebase_admin
from firebase_admin import credentials, firestore

cred = credentials.Certificate("firebase_credentials.json")
firebase_admin.initialize_app(cred)
db = firestore.client()


def calculate_score(impact_doc: dict) -> float:
    return (
        impact_doc.get("solutions_submitted", 0) * 10
        + impact_doc.get("solutions_validated", 0) * 20
        + impact_doc.get("problems_created", 0) * 5
        + impact_doc.get("feedbacks_given", 0) * 2
    )


def fix():
    users = db.collection("users").stream()
    fixed = 0

    for user_snap in users:
        user = user_snap.to_dict()
        uid = user["uid"]

        # Get real impact counters
        impact_snap = db.collection("impact").document(uid).get()

        if impact_snap.exists:
            real_score = calculate_score(impact_snap.to_dict())
        else:
            real_score = 0.0
            # Create empty impact doc
            db.collection("impact").document(uid).set({
                "uid": uid,
                "solutions_submitted": 0,
                "solutions_validated": 0,
                "problems_created": 0,
                "feedbacks_given": 0,
            })

        old_score = user.get("impact_score", -1)
        if old_score != real_score:
            db.collection("users").document(uid).update({"impact_score": real_score})
            print(f"Fixed {user.get('name', uid)}: {old_score} → {real_score}")
            fixed += 1
        else:
            print(f"OK   {user.get('name', uid)}: score={real_score}")

    print(f"\nDone. Fixed {fixed} user(s).")


if __name__ == "__main__":
    fix()
