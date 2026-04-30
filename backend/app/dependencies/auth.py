from __future__ import annotations

from dataclasses import dataclass

from fastapi import Depends, Header, HTTPException, status
from firebase_admin import auth

from app.core.config import get_settings
from app.core.firebase import get_firestore_client, firebase_status


@dataclass
class AuthActor:
    user_id: str
    role: str


def get_current_actor(authorization: str | None = Header(default=None)) -> AuthActor:
    settings = get_settings()

    if settings.use_mock_data or firebase_status() != "connected":
        return AuthActor(user_id="dev-user", role="admin")

    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Missing bearer token")

    id_token = authorization.split(" ", 1)[1].strip()
    if not id_token:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid bearer token")

    try:
        decoded = auth.verify_id_token(id_token)
    except Exception as exc:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Token verification failed") from exc

    uid = str(decoded.get("uid", ""))
    if not uid:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Token missing uid")

    client = get_firestore_client()
    role = "student"
    if client is not None:
        snapshot = client.collection("users").document(uid).get()
        if snapshot.exists:
            role = (snapshot.to_dict() or {}).get("role", "student")

    return AuthActor(user_id=uid, role=role)


def require_staff_or_admin(actor: AuthActor = Depends(get_current_actor)) -> AuthActor:
    if actor.role not in {"staff", "admin"}:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Staff/Admin access required")
    return actor


def require_admin(actor: AuthActor = Depends(get_current_actor)) -> AuthActor:
    if actor.role != "admin":
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Admin access required")
    return actor
