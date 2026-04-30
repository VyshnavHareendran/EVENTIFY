from fastapi import APIRouter, Depends

from app.dependencies.auth import AuthActor, get_current_actor, require_admin
from app.schemas.notification import (
    DeviceTokenResponse,
    DeviceTokenUpsertRequest,
    ReminderDispatchResponse,
)
from app.services.notification_service import NotificationService, get_notification_service

router = APIRouter()


@router.post("/tokens", response_model=DeviceTokenResponse)
async def upsert_device_token(
    payload: DeviceTokenUpsertRequest,
    service: NotificationService = Depends(get_notification_service),
    actor: AuthActor = Depends(get_current_actor),
) -> DeviceTokenResponse:
    target_user_id = payload.user_id if actor.role == "admin" else actor.user_id
    return service.upsert_device_token(
        user_id=target_user_id,
        token=payload.token,
        platform=payload.platform,
    )


@router.post("/reminders/dispatch", response_model=ReminderDispatchResponse)
async def dispatch_reminders(
    service: NotificationService = Depends(get_notification_service),
    _: AuthActor = Depends(require_admin),
) -> ReminderDispatchResponse:
    return service.dispatch_day_before_reminders()
