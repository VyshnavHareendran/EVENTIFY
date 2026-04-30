from __future__ import annotations

from datetime import UTC, datetime
from uuid import uuid4

from app.core.config import get_settings
from app.core.firebase import get_firestore_client
from app.schemas.registration import ParticipantType, RegistrationResponse


class RegistrationRepository:
    def __init__(self) -> None:
        self._settings = get_settings()
        self._registrations: list[RegistrationResponse] = []

    def list(self, event_id: str | None = None) -> list[RegistrationResponse]:
        items = self._list_all()
        if event_id is None:
            return items
        return [item for item in items if item.event_id == event_id]

    def list_by_user(self, user_id: str) -> list[RegistrationResponse]:
        return [item for item in self._list_all() if item.user_id == user_id]

    def find(self, event_id: str, user_id: str) -> RegistrationResponse | None:
        for item in self._list_all():
            if item.event_id == event_id and item.user_id == user_id:
                return item
        return None

    def save(self, registration: RegistrationResponse) -> None:
        if self._settings.use_mock_data or get_firestore_client() is None:
            for index, item in enumerate(self._registrations):
                if item.id == registration.id:
                    self._registrations[index] = registration
                    return
            self._registrations.append(registration)
            return

        client = get_firestore_client()
        assert client is not None
        data = registration.model_dump()
        data.pop("id", None)
        client.collection("registrations").document(registration.id).set(data)

    def delete_by_inactive_event_ids(self, active_event_ids: set[str]) -> None:
        if self._settings.use_mock_data or get_firestore_client() is None:
            self._registrations = [item for item in self._registrations if item.event_id in active_event_ids]
            return

        client = get_firestore_client()
        assert client is not None
        docs = client.collection("registrations").stream()
        for doc in docs:
            data = doc.to_dict() or {}
            if data.get("event_id") not in active_event_ids:
                doc.reference.delete()

    def create_new(
        self,
        *,
        event_id: str,
        user_id: str,
        name: str,
        email: str,
        participant_type: ParticipantType,
        attendee_code: str | None,
        interests: list[str],
    ) -> RegistrationResponse:
        if self._settings.use_mock_data or get_firestore_client() is None:
            reg_id = f"reg-{len(self._registrations) + 1:03d}"
        else:
            client = get_firestore_client()
            assert client is not None
            reg_id = client.collection("registrations").document().id

        return RegistrationResponse(
            id=reg_id,
            event_id=event_id,
            user_id=user_id,
            name=name,
            email=email,
            participant_type=participant_type,
            attendee_code=attendee_code,
            interests=interests,
            attendance_marked=False,
            issued_qr_token=f"EVTIFY:{event_id}:{uuid4().hex}",
            registered_at=datetime.now(UTC),
        )

    def _list_all(self) -> list[RegistrationResponse]:
        if self._settings.use_mock_data or get_firestore_client() is None:
            return list(self._registrations)

        client = get_firestore_client()
        assert client is not None
        docs = client.collection("registrations").stream()
        items: list[RegistrationResponse] = []
        for doc in docs:
            data = doc.to_dict() or {}
            data["id"] = doc.id
            items.append(RegistrationResponse(**data))
        return items


_registration_repository = RegistrationRepository()


def get_registration_repository() -> RegistrationRepository:
    return _registration_repository
