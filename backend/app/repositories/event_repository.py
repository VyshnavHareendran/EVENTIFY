from __future__ import annotations

from copy import deepcopy
from datetime import UTC, datetime

from app.core.config import get_settings
from app.core.firebase import get_firestore_client
from app.data.seed_data import EVENTS
from app.schemas.event import EventCreate, EventResponse


class EventRepository:
    def __init__(self) -> None:
        self._settings = get_settings()
        self._events: list[EventResponse] = [EventResponse(**event) for event in deepcopy(EVENTS)]

    def list(self) -> list[EventResponse]:
        if self._settings.use_mock_data or get_firestore_client() is None:
            return list(self._events)

        client = get_firestore_client()
        assert client is not None
        docs = client.collection("events").stream()
        items: list[EventResponse] = []
        for doc in docs:
            data = doc.to_dict() or {}
            data["id"] = doc.id
            items.append(EventResponse(**data))
        return items

    def get(self, event_id: str) -> EventResponse | None:
        if self._settings.use_mock_data or get_firestore_client() is None:
            for event in self._events:
                if event.id == event_id:
                    return event
            return None

        client = get_firestore_client()
        assert client is not None
        doc = client.collection("events").document(event_id).get()
        if not doc.exists:
            return None
        data = doc.to_dict() or {}
        data["id"] = doc.id
        return EventResponse(**data)

    def create(self, payload: EventCreate) -> EventResponse:
        if self._settings.use_mock_data or get_firestore_client() is None:
            event = EventResponse(
                id=f"evt-{len(self._events) + 1:03d}",
                registered_count=0,
                recommended_score=0.5,
                is_completed=payload.starts_at <= datetime.now(UTC),
                **payload.model_dump(),
            )
            self._events.append(event)
            return event

        client = get_firestore_client()
        assert client is not None
        doc_ref = client.collection("events").document()
        event = EventResponse(
            id=doc_ref.id,
            registered_count=0,
            recommended_score=0.5,
            is_completed=payload.starts_at <= datetime.now(UTC),
            **payload.model_dump(),
        )
        data = event.model_dump()
        data.pop("id", None)
        doc_ref.set(data)
        return event

    def upsert(self, event: EventResponse) -> None:
        if self._settings.use_mock_data or get_firestore_client() is None:
            for index, item in enumerate(self._events):
                if item.id == event.id:
                    self._events[index] = event
                    return
            self._events.append(event)
            return

        client = get_firestore_client()
        assert client is not None
        payload = event.model_dump()
        payload.pop("id", None)
        client.collection("events").document(event.id).set(payload)


_event_repository = EventRepository()


def get_event_repository() -> EventRepository:
    return _event_repository
