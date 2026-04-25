"""
In-memory Firestore replacement for dev/demo mode.
Mimics the Firestore client API used by firestore_helpers.py.
"""
from collections import defaultdict
from typing import Any
import copy


class _FakeDoc:
    def __init__(self, data: dict | None):
        self._data = data

    @property
    def exists(self) -> bool:
        return self._data is not None

    def to_dict(self) -> dict:
        return copy.deepcopy(self._data) if self._data else {}


class _FakeQuery:
    def __init__(self, collection_data: list[dict]):
        self._data = collection_data

    def where(self, field, op, value):
        def _match(doc):
            v = doc.get(field)
            if op == "==": return v == value
            if op == ">":  return v is not None and v > value
            if op == "<":  return v is not None and v < value
            if op == ">=": return v is not None and v >= value
            if op == "<=": return v is not None and v <= value
            return True
        return _FakeQuery([d for d in self._data if _match(d)])

    def order_by(self, field):
        return _FakeQuery(sorted(self._data, key=lambda d: d.get(field, "")))

    def limit(self, n):
        return _FakeQuery(self._data[:n])

    def stream(self):
        return [_FakeDoc(d) for d in self._data]


class _FakeDocRef:
    def __init__(self, store: dict, col: str, doc_id: str):
        self._store = store
        self._col = col
        self._doc_id = doc_id

    def set(self, data: dict):
        self._store[self._col][self._doc_id] = copy.deepcopy(data)

    def get(self) -> _FakeDoc:
        return _FakeDoc(self._store[self._col].get(self._doc_id))

    def update(self, data: dict):
        existing = self._store[self._col].get(self._doc_id, {})
        existing.update(data)
        self._store[self._col][self._doc_id] = existing

    def delete(self):
        self._store[self._col].pop(self._doc_id, None)


class _FakeCollection:
    def __init__(self, store: dict, col: str):
        self._store = store
        self._col = col

    def document(self, doc_id: str) -> _FakeDocRef:
        return _FakeDocRef(self._store, self._col, doc_id)

    def where(self, field, op, value):
        docs = list(self._store[self._col].values())
        return _FakeQuery(docs).where(field, op, value)

    def order_by(self, field):
        docs = list(self._store[self._col].values())
        return _FakeQuery(docs).order_by(field)

    def limit(self, n):
        docs = list(self._store[self._col].values())
        return _FakeQuery(docs).limit(n)

    def stream(self):
        return [_FakeDoc(d) for d in self._store[self._col].values()]


class MemoryStore:
    _inst = None

    def __init__(self):
        self._store: dict[str, dict] = defaultdict(dict)
        self._seed_demo_data()

    @classmethod
    def instance(cls):
        if cls._inst is None:
            cls._inst = cls()
        return cls._inst

    def collection(self, name: str) -> _FakeCollection:
        return _FakeCollection(self._store, name)

    def _seed_demo_data(self):
        """Pre-load demo data so the app has content on first launch."""
        from datetime import datetime, timezone
        now = datetime.now(timezone.utc).isoformat()

        # Demo user
        self._store["users"]["demo_uid_001"] = {
            "uid": "demo_uid_001",
            "email": "demo@rclos.app",
            "name": "Ravi Kumar",
            "role": "student",
            "impact_score": 87.0,
            "created_at": now,
        }

        # Demo problems
        problems = [
            {
                "id": "prob_001",
                "title": "No clean water in our village",
                "description": "We walk 5km daily to fetch water from a river that is often contaminated.",
                "domain": "health",
                "constraints": {"cost": "low", "electricity": "none", "environment": "rural"},
                "location": "Barmer, Rajasthan",
                "created_by": "demo_uid_001",
                "created_at": now,
                "solution_count": 3,
            },
            {
                "id": "prob_002",
                "title": "No solar lighting in our school",
                "description": "Our school has no electricity. Students cannot study after sunset.",
                "domain": "education",
                "constraints": {"cost": "low", "electricity": "none", "environment": "rural"},
                "location": "Jaisalmer, Rajasthan",
                "created_by": "demo_uid_001",
                "created_at": now,
                "solution_count": 5,
            },
            {
                "id": "prob_003",
                "title": "Crop failure due to irregular rainfall",
                "description": "Farmers lose 60% of crops every year due to unpredictable monsoon.",
                "domain": "agriculture",
                "constraints": {"cost": "medium", "electricity": "limited", "environment": "rural"},
                "location": "Vidarbha, Maharashtra",
                "created_by": "demo_uid_001",
                "created_at": now,
                "solution_count": 7,
            },
        ]
        for p in problems:
            self._store["problems"][p["id"]] = p

        # Demo impact
        self._store["impact"]["demo_uid_001"] = {
            "uid": "demo_uid_001",
            "solutions_submitted": 5,
            "solutions_validated": 3,
            "problems_created": 2,
            "feedbacks_given": 6,
            "last_updated": now,
        }

        # Demo learning progress
        for concept, level, score in [
            ("Introduction", "strong", 90),
            ("Problem Identification", "strong", 85),
            ("Solar Energy", "partial", 68),
        ]:
            key = f"demo_uid_001_{concept}"
            self._store["learning_progress"][key] = {
                "uid": "demo_uid_001",
                "concept": concept,
                "score": score,
                "understanding_level": level,
                "last_evaluated": now,
            }
