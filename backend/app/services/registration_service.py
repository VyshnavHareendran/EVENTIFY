from datetime import UTC, datetime
from uuid import uuid4

from app.repositories.attendance_repository import get_attendance_repository
from app.repositories.registration_repository import RegistrationRepository, get_registration_repository
from app.schemas.attendance import AttendanceRecord
from app.schemas.registration import AttendanceMarkRequest, RegistrationCreate, RegistrationResponse
from app.services.event_service import get_event_service


class RegistrationService:
    def __init__(self, repository: RegistrationRepository | None = None) -> None:
        self._repository = repository or get_registration_repository()

    @property
    def items(self) -> list[RegistrationResponse]:
        return self._repository.list()

    async def register(self, payload: RegistrationCreate) -> RegistrationResponse:
        self._purge_expired_registrations()

        event_service = get_event_service()
        event = await event_service.get_event(payload.event_id)
        if event is None:
            raise ValueError("Selected event does not exist")
        if event.is_completed:
            raise ValueError("Registration closed: event date is finished")

        existing = self._repository.find(payload.event_id, payload.user_id)
        if existing is not None:
            raise ValueError("User is already registered for this event")

        if event.registered_count >= event.capacity:
            raise ValueError("Event capacity reached")

        event_service.increment_registered_count(payload.event_id)

        registration = self._repository.create_new(
            event_id=payload.event_id,
            user_id=payload.user_id,
            name=payload.name,
            email=payload.email,
            participant_type=payload.participant_type,
            attendee_code=payload.attendee_code,
            interests=payload.interests,
        )
        self._repository.save(registration)
        return registration

    async def mark_attendance(self, payload: AttendanceMarkRequest) -> RegistrationResponse:
        self._purge_expired_registrations()

        await self._validate_location_match(payload)
        registration = self._find_attendance_registration(payload)
        if registration is None:
            raise ValueError("Registration not found for attendance validation")
        if registration.attendance_marked:
            raise ValueError("Attendance already marked")

        now = datetime.now(UTC)
        updated = registration.model_copy(
            update={
                "attendance_marked": True,
                "attended_at": now,
                "verified_by": payload.verifier_id,
            },
        )
        self._repository.save(updated)

        attendance_repository = get_attendance_repository()
        attendance_repository.save(
            AttendanceRecord(
                id=f"att-{uuid4().hex}",
                event_id=updated.event_id,
                user_id=updated.user_id,
                registration_id=updated.id,
                verifier_id=payload.verifier_id,
                status="present",
                timestamp=now,
            )
        )
        return updated

    async def list_registrations(self, event_id: str | None = None) -> list[RegistrationResponse]:
        self._purge_expired_registrations()
        return self._repository.list(event_id=event_id)

    def find_by_user(self, user_id: str) -> list[RegistrationResponse]:
        self._purge_expired_registrations()
        return self._repository.list_by_user(user_id)

    def _find_attendance_registration(self, payload: AttendanceMarkRequest) -> RegistrationResponse | None:
        items = self._repository.list(event_id=payload.event_id)
        if payload.scan_code:
            normalized_scan_code = payload.scan_code.strip()
            for item in items:
                if normalized_scan_code in {item.issued_qr_token, item.attendee_code, item.user_id}:
                    return item

        if payload.user_id:
            return self._repository.find(payload.event_id, payload.user_id)

        return None

    async def _validate_location_match(self, payload: AttendanceMarkRequest) -> None:
        event_service = get_event_service()
        event = await event_service.get_event(payload.event_id)
        if event is None:
            raise ValueError("Selected event does not exist")

        submitted = payload.verifier_location.strip().lower()
        event_venue = event.venue.strip().lower()
        if submitted != event_venue:
            raise ValueError("Attendance failed: verifier location does not match event venue")

    def _purge_expired_registrations(self) -> None:
        event_service = get_event_service()
        active_event_ids = event_service.get_active_event_ids()
        self._repository.delete_by_inactive_event_ids(active_event_ids)


_registration_service = RegistrationService()


def get_registration_service() -> RegistrationService:
    return _registration_service
