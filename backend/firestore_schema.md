# RCLOS – Firestore Schema

## Collections Overview

```
firestore/
├── users/
├── problems/
├── solutions/
├── feedback/
├── learning_progress/
└── impact/
```

---

## 📁 `users/{uid}`

Stores user profile and role.

```json
{
  "uid": "firebase_uid_abc123",
  "email": "ravi@example.com",
  "name": "Ravi Kumar",
  "role": "student",           // "student" | "rural_user" | "hybrid"
  "impact_score": 87.0,
  "created_at": "2024-01-15T10:30:00Z"
}
```

---

## 📁 `problems/{problem_id}`

Real-world problems posted by users.

```json
{
  "id": "prob_uuid_001",
  "title": "No clean water in our village",
  "description": "We walk 5km daily to fetch water from a river.",
  "domain": "health",           // "health" | "agriculture" | "education" | "energy" | "other"
  "constraints": {
    "cost": "low",              // "low" | "medium" | "high"
    "electricity": "none",      // "available" | "limited" | "none"
    "environment": "rural"      // "urban" | "rural" | "remote"
  },
  "location": "Barmer, Rajasthan",
  "created_by": "firebase_uid_abc123",
  "created_at": "2024-01-15T11:00:00Z",
  "solution_count": 3
}
```

---

## 📁 `solutions/{solution_id}`

Solutions submitted to problems.

```json
{
  "id": "sol_uuid_001",
  "problem_id": "prob_uuid_001",
  "description": "Install a hand pump near the school using community funds.",
  "approach": "Community-funded borewell with local NGO support",
  "resources_used": ["borewell kit", "community labor", "NGO grant"],
  "submitted_by": "firebase_uid_xyz",
  "submitted_at": "2024-01-16T09:00:00Z",
  "validation_status": "validated",  // "pending" | "validated" | "rejected"
  "constraint_check": {
    "passed": true,
    "cost_ok": true,
    "electricity_ok": true,
    "environment_ok": true,
    "notes": "Solution fits within low-cost, no-electricity constraints."
  }
}
```

---

## 📁 `feedback/{feedback_id}`

Feedback on solutions (text or voice).

```json
{
  "id": "fb_uuid_001",
  "solution_id": "sol_uuid_001",
  "rating": 4,                  // 1-5
  "comment": "Great idea but needs a funding plan.",
  "voice_url": "https://storage.googleapis.com/rclos/voice/fb_001.mp3",
  "submitted_by": "firebase_uid_rural_001",
  "submitted_at": "2024-01-17T14:00:00Z"
}
```

---

## 📁 `learning_progress/{uid}_{concept}`

Tracks per-user, per-concept learning state.

```json
{
  "uid": "firebase_uid_abc123",
  "concept": "photosynthesis",
  "score": 75,
  "understanding_level": "partial",  // "strong" | "partial" | "weak"
  "last_evaluated": "2024-01-15T12:00:00Z"
}
```

---

## 📁 `impact/{uid}`

Aggregated impact counters per user.

```json
{
  "uid": "firebase_uid_abc123",
  "solutions_submitted": 5,
  "solutions_validated": 3,
  "problems_created": 2,
  "feedbacks_given": 6,
  "last_updated": "2024-01-18T08:00:00Z"
}
```

---

## Firestore Indexes Required

| Collection          | Fields                        | Type       |
|---------------------|-------------------------------|------------|
| `problems`          | `domain` ASC, `created_at` DESC | Composite |
| `learning_progress` | `uid` ASC, `last_evaluated` DESC | Composite |
| `solutions`         | `problem_id` ASC, `submitted_at` DESC | Composite |
