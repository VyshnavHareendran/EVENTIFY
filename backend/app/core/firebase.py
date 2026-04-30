from pathlib import Path

import firebase_admin
from firebase_admin import credentials, firestore

from app.core.config import get_settings

_firebase_enabled = False


def initialize_firebase() -> None:
    global _firebase_enabled
    settings = get_settings()

    if settings.use_mock_data:
        _firebase_enabled = False
        return

    if firebase_admin._apps:
        _firebase_enabled = True
        return

    if not settings.firebase_credentials_path:
        _firebase_enabled = False
        return

    credentials_path = Path(settings.firebase_credentials_path)
    if not credentials_path.exists():
        _firebase_enabled = False
        return

    firebase_admin.initialize_app(credentials.Certificate(str(credentials_path)))
    _firebase_enabled = True


def firebase_status() -> str:
    return "connected" if _firebase_enabled else "mock"


def get_firestore_client():
    if not _firebase_enabled:
        return None
    return firestore.client()
