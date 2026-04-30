from datetime import datetime

from pydantic import BaseModel, Field


class DeviceTokenUpsertRequest(BaseModel):
    user_id: str
    token: str = Field(min_length=20)
    platform: str = Field(default="unknown")


class DeviceTokenResponse(BaseModel):
    user_id: str
    token: str
    platform: str
    updated_at: datetime


class ReminderDispatchResponse(BaseModel):
    sent_count: int
    skipped_count: int
    total_targets: int
