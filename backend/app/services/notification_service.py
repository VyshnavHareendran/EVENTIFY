from __future__ import annotations

from datetime import UTC, datetime, timedelta

from firebase_admin import messaging

from app.repositories.notification_repository import NotificationRepository, get_notification_repository
from app.schemas.notification import DeviceTokenResponse, ReminderDispatchResponse
from app.services.event_service import get_event_service
from app.services.registration_service import get_registration_service


class NotificationService:
    def __init__(self, repository: NotificationRepository | None = None) -> None:
        self._repository = repository or get_notification_repository()

    def upsert_device_token(self, user_id: str, token: str, platform: str) -> DeviceTokenResponse:
        normalized_token = token.strip()
        normalized_platform = platform.strip() or "unknown"
        return self._repository.upsert_token(user_id=user_id, token=normalized_token, platform=normalized_platform)

    def dispatch_day_before_reminders(self) -> ReminderDispatchResponse:
        event_service = get_event_service()
        registration_service = get_registration_service()

        active_event_ids = event_service.get_active_event_ids()
        now = datetime.now(UTC)
        cutoff = now + timedelta(days=1)

        reminder_events: dict[str, str] = {}
        for event in event_service.all_events():
            if event.id not in active_event_ids:
                continue
            if now < event.starts_at <= cutoff:
                reminder_events[event.id] = event.title

        if not reminder_events:
            return ReminderDispatchResponse(sent_count=0, skipped_count=0, total_targets=0)

        registrations = registration_service.items
        target_pairs: set[tuple[str, str]] = set()
        for item in registrations:
            if item.event_id in reminder_events:
                target_pairs.add((item.user_id, item.event_id))

        sent_count = 0
        skipped_count = 0

        for user_id, event_id in target_pairs:
            tokens = self._repository.list_tokens_for_user(user_id)
            if not tokens:
                skipped_count += 1
                continue

            try:
                response = messaging.send_each_for_multicast(
                    messaging.MulticastMessage(
                        tokens=tokens,
                        notification=messaging.Notification(
                            title="Event reminder",
                            body=f"Your registered event '{reminder_events[event_id]}' starts within 24 hours.",
                        ),
                        data={"event_id": event_id, "type": "event_reminder"},
                    )
                )
                sent_count += response.success_count
                skipped_count += response.failure_count
            except Exception:
                skipped_count += len(tokens)

        return ReminderDispatchResponse(
            sent_count=sent_count,
            skipped_count=skipped_count,
            total_targets=len(target_pairs),
        )


_notification_service = NotificationService()


def get_notification_service() -> NotificationService:
    return _notification_service
