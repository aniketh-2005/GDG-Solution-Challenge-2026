"""
Async-friendly Firestore helpers.
Works with both real Firestore (thread pool) and the in-memory dev store (direct).
"""
import asyncio
from functools import partial
from app.core.firebase import get_db, is_dev_mode


async def set_doc(path: str, data: dict) -> None:
    col, doc_id = _split(path)
    if is_dev_mode():
        get_db().collection(col).document(doc_id).set(data)
        return
    db = get_db()
    ref = db.collection(col).document(doc_id)
    await _run(ref.set, data)


async def get_doc(path: str) -> dict | None:
    col, doc_id = _split(path)
    if is_dev_mode():
        snap = get_db().collection(col).document(doc_id).get()
        return snap.to_dict() if snap.exists else None
    db = get_db()
    ref = db.collection(col).document(doc_id)
    snap = await _run(ref.get)
    return snap.to_dict() if snap.exists else None


async def update_doc(path: str, data: dict) -> None:
    col, doc_id = _split(path)
    if is_dev_mode():
        get_db().collection(col).document(doc_id).update(data)
        return
    db = get_db()
    ref = db.collection(col).document(doc_id)
    await _run(ref.update, data)


async def delete_doc(path: str) -> None:
    col, doc_id = _split(path)
    if is_dev_mode():
        get_db().collection(col).document(doc_id).delete()
        return
    db = get_db()
    ref = db.collection(col).document(doc_id)
    await _run(ref.delete)


async def query_collection(
    collection: str,
    filters: list[tuple] | None = None,
    order_by: str | None = None,
    limit: int = 50,
) -> list[dict]:
    if is_dev_mode():
        ref = get_db().collection(collection)
        for field, op, value in (filters or []):
            ref = ref.where(field, op, value)
        if order_by:
            ref = ref.order_by(order_by)
        ref = ref.limit(limit)
        return [doc.to_dict() for doc in ref.stream()]

    db = get_db()
    ref = db.collection(collection)
    for field, op, value in (filters or []):
        # Use keyword argument to avoid deprecation warning
        ref = ref.where(filter=_make_filter(field, op, value))
    if order_by:
        ref = ref.order_by(order_by)
    ref = ref.limit(limit)

    def _fetch():
        return [doc.to_dict() for doc in ref.stream()]

    return await _run(_fetch)


def _make_filter(field: str, op: str, value):
    """Build a Firestore FieldFilter to avoid deprecated positional where()."""
    try:
        from google.cloud.firestore_v1.base_query import FieldFilter
        return FieldFilter(field, op, value)
    except ImportError:
        # Older SDK fallback — just return a tuple the old way
        return (field, op, value)


def _run(fn, *args, **kwargs):
    loop = asyncio.get_event_loop()
    return loop.run_in_executor(None, partial(fn, *args, **kwargs))


def _split(path: str) -> tuple[str, str]:
    parts = path.split("/", 1)
    if len(parts) != 2:
        raise ValueError(f"Invalid Firestore path: '{path}'")
    return parts[0], parts[1]
