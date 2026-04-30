from datetime import UTC, datetime

from app.repositories.event_repository import EventRepository, get_event_repository
from app.schemas.event import EventCreate, EventResponse


class EventService:
    def __init__(self, repository: EventRepository | None = None) -> None:
        self._repository = repository or get_event_repository()

    async def list_events(self, recommended_for: str | None = None) -> list[EventResponse]:
        events = self._refresh_completion_status(self._repository.list())
        active_events = [event for event in events if not event.is_completed]
        if not recommended_for:
            return active_events

        return sorted(active_events, key=lambda item: item.recommended_score, reverse=True)

    async def get_event(self, event_id: str) -> EventResponse | None:
        event = self._repository.get(event_id)
        if event is None:
            return None

        now = datetime.now(UTC)
        should_be_completed = event.starts_at <= now
        if event.is_completed != should_be_completed:
            updated = event.model_copy(update={"is_completed": should_be_completed})
            self._repository.upsert(updated)
            return updated

        return event

    async def create_event(self, payload: EventCreate) -> EventResponse:
        return self._repository.create(payload)

    def increment_registered_count(self, event_id: str) -> EventResponse | None:
        event = self._repository.get(event_id)
        if event is None:
            return None
        updated = event.model_copy(update={"registered_count": event.registered_count + 1})
        self._repository.upsert(updated)
        return updated

    def get_active_event_ids(self) -> set[str]:
        events = self._refresh_completion_status(self._repository.list())
        return {event.id for event in events if not event.is_completed}

    def all_events(self) -> list[EventResponse]:
        return self._refresh_completion_status(self._repository.list())

    def _refresh_completion_status(self, events: list[EventResponse]) -> list[EventResponse]:
        now = datetime.now(UTC)
        updated_events: list[EventResponse] = []
        for event in events:
            should_be_completed = event.starts_at <= now
            if event.is_completed != should_be_completed:
                updated = event.model_copy(update={"is_completed": should_be_completed})
                self._repository.upsert(updated)
                updated_events.append(updated)
            else:
                updated_events.append(event)
        return updated_events


_event_service = EventService()


def get_event_service() -> EventService:
    return _event_service
