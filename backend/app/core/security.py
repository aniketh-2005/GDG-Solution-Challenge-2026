from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from app.core.firebase import is_dev_mode, get_db

bearer_scheme = HTTPBearer()


async def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
) -> dict:
    token = credentials.credentials

    if is_dev_mode():
        # Dev fallback – accept mock tokens
        uid = token.replace("mock_token_", "") if token.startswith("mock_token_") else "dev_user"
        db = get_db()
        snap = db.collection("users").document(uid).get()
        if snap.exists:
            return snap.to_dict()
        profile = {"uid": uid, "email": f"{uid}@dev.rclos", "name": uid, "role": "student", "impact_score": 0.0}
        db.collection("users").document(uid).set(profile)
        return profile

    # Production – verify real Firebase ID token
    from firebase_admin import auth
    try:
        decoded = auth.verify_id_token(token)
    except auth.ExpiredIdTokenError:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Token expired")
    except auth.InvalidIdTokenError:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid token")
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail=str(e))

    uid = decoded["uid"]
    db = get_db()
    snap = db.collection("users").document(uid).get()
    profile = snap.to_dict() if snap.exists else {}

    return {
        "uid": uid,
        "email": decoded.get("email", ""),
        "name": decoded.get("name", profile.get("name", "")),
        "role": profile.get("role", "student"),
        **profile,
    }


def require_role(*roles: str):
    async def _check(user: dict = Depends(get_current_user)):
        if user.get("role") not in roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Role '{user.get('role')}' not allowed.",
            )
        return user
    return _check
