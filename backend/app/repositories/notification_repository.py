from __future__ import annotations

from datetime import UTC, datetime

from app.core.config import get_settings
from app.core.firebase import get_firestore_client
from app.schemas.notification import DeviceTokenResponse


class NotificationRepository:
    def __init__(self) -> None:
        self._settings = get_settings()
        self._tokens_by_user: dict[str, dict[str, DeviceTokenResponse]] = {}

    def upsert_token(self, user_id: str, token: str, platform: str) -> DeviceTokenResponse:
        record = DeviceTokenResponse(
            user_id=user_id,
            token=token,
            platform=platform,
            updated_at=datetime.now(UTC),
        )

        if self._settings.use_mock_data or get_firestore_client() is None:
            user_tokens = self._tokens_by_user.setdefault(user_id, {})
            user_tokens[token] = record
            return record

        client = get_firestore_client()
        assert client is not None
        doc_id = f"{user_id}_{token[:24]}"
        client.collection("user_device_tokens").document(doc_id).set(record.model_dump())
        return record

    def list_tokens_for_user(self, user_id: str) -> list[str]:
        if self._settings.use_mock_data or get_firestore_client() is None:
            return list(self._tokens_by_user.get(user_id, {}).keys())

        client = get_firestore_client()
        assert client is not None
        docs = client.collection("user_device_tokens").where("user_id", "==", user_id).stream()
        tokens: list[str] = []
        for doc in docs:
            data = doc.to_dict() or {}
            token = data.get("token")
            if isinstance(token, str) and token:
                tokens.append(token)
        return tokens


_notification_repository = NotificationRepository()


def get_notification_repository() -> NotificationRepository:
    return _notification_repository
