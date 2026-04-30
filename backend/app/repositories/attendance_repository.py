from __future__ import annotations

from copy import deepcopy
from datetime import UTC, datetime

from app.core.config import get_settings
from app.core.firebase import get_firestore_client
from app.data.seed_data import ATTENDANCE
from app.schemas.attendance import AttendanceRecord


class AttendanceRepository:
    def __init__(self) -> None:
        self._settings = get_settings()
        self._items = [
            AttendanceRecord(
                id=item["id"],
                event_id=item["eventId"],
                user_id=item["userId"],
                registration_id=item.get("registrationId", ""),
                verifier_id=item.get("verifierId", "seed"),
                status=item.get("status", "present"),
                timestamp=item.get("timestamp", datetime.now(UTC)),
            )
            for item in deepcopy(ATTENDANCE)
        ]

    def save(self, record: AttendanceRecord) -> None:
        if self._settings.use_mock_data or get_firestore_client() is None:
            self._items = [item for item in self._items if item.id != record.id]
            self._items.append(record)
            return

        client = get_firestore_client()
        assert client is not None
        payload = record.model_dump()
        payload.pop("id", None)
        client.collection("attendance").document(record.id).set(payload)


_attendance_repository = AttendanceRepository()


def get_attendance_repository() -> AttendanceRepository:
    return _attendance_repository
