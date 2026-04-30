from fastapi import APIRouter, Depends, HTTPException, status

from app.dependencies.auth import AuthActor, get_current_actor, require_staff_or_admin
from app.schemas.registration import (
    AttendanceMarkRequest,
    RegistrationCreate,
    RegistrationListResponse,
    RegistrationResponse,
)
from app.services.registration_service import RegistrationService, get_registration_service

router = APIRouter()


@router.post("", response_model=RegistrationResponse, status_code=status.HTTP_201_CREATED)
async def register_for_event(
    payload: RegistrationCreate,
    service: RegistrationService = Depends(get_registration_service),
    actor: AuthActor = Depends(get_current_actor),
) -> RegistrationResponse:
    if payload.user_id != actor.user_id and actor.role != "admin":
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Cannot register on behalf of another user")
    try:
        return await service.register(payload)
    except ValueError as exc:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(exc)) from exc


@router.get("", response_model=RegistrationListResponse)
async def list_registrations(
    event_id: str | None = None,
    service: RegistrationService = Depends(get_registration_service),
    _: AuthActor = Depends(get_current_actor),
) -> RegistrationListResponse:
    items = await service.list_registrations(event_id=event_id)
    return RegistrationListResponse(items=items, total=len(items))


@router.post("/attendance", response_model=RegistrationResponse)
async def mark_attendance(
    payload: AttendanceMarkRequest,
    service: RegistrationService = Depends(get_registration_service),
    _: AuthActor = Depends(require_staff_or_admin),
) -> RegistrationResponse:
    try:
        return await service.mark_attendance(payload)
    except ValueError as exc:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(exc)) from exc
