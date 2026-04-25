"""
Firebase wrapper with DEV MODE fallback.
When FIREBASE_CREDENTIALS_PATH is not set or file doesn't exist,
the app runs with an in-memory mock store — no Firebase account needed.
"""
import os
from app.core.config import settings

_app = None
_dev_mode = False


def init_firebase():
    global _app, _dev_mode
    cred_path = settings.FIREBASE_CREDENTIALS_PATH
    if not cred_path or not os.path.exists(cred_path):
        print("⚠️  No Firebase credentials found — running in DEV MODE (in-memory store)")
        _dev_mode = True
        return None

    import firebase_admin
    from firebase_admin import credentials, firestore, storage
    if not firebase_admin._apps:
        cred = credentials.Certificate(cred_path)
        _app = firebase_admin.initialize_app(cred, {
            "storageBucket": f"{cred.project_id}.appspot.com"
        })
    _dev_mode = False
    return _app


def is_dev_mode() -> bool:
    return _dev_mode


def get_db():
    if _dev_mode:
        from app.db.memory_store import MemoryStore
        return MemoryStore.instance()
    from firebase_admin import firestore
    return firestore.client()


def get_auth():
    if _dev_mode:
        return None
    from firebase_admin import auth
    return auth


def get_storage():
    if _dev_mode:
        return None
    from firebase_admin import storage
    return storage.bucket()
