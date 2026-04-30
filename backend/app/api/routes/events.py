from fastapi import APIRouter, Depends, HTTPException, Query, status

from app.dependencies.auth import AuthActor, get_current_actor, require_admin
from app.schemas.event import EventCreate, EventListResponse, EventResponse
from app.services.event_service import EventService, get_event_service

router = APIRouter()


@router.get("", response_model=EventListResponse)
async def list_events(
    recommended_for: str | None = Query(default=None),
    service: EventService = Depends(get_event_service),
    _: AuthActor = Depends(get_current_actor),
) -> EventListResponse:
    events = await service.list_events(recommended_for=recommended_for)
    return EventListResponse(items=events, total=len(events))


@router.get("/{event_id}", response_model=EventResponse)
async def get_event(
    event_id: str,
    service: EventService = Depends(get_event_service),
    _: AuthActor = Depends(get_current_actor),
) -> EventResponse:
    event = await service.get_event(event_id)
    if event is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Event not found")
    return event


@router.post("", response_model=EventResponse, status_code=status.HTTP_201_CREATED)
async def create_event(
    payload: EventCreate,
    service: EventService = Depends(get_event_service),
    _: AuthActor = Depends(require_admin),
) -> EventResponse:
    return await service.create_event(payload)
