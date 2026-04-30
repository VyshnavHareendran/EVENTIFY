from datetime import datetime
from enum import Enum

from pydantic import BaseModel, Field


class ParticipantType(str, Enum):
    student = "student"
    outsider = "outsider"


class RegistrationCreate(BaseModel):
    event_id: str
    user_id: str
    name: str = Field(min_length=2, max_length=80)
    email: str = Field(min_length=5, max_length=120)
    participant_type: ParticipantType
    attendee_code: str | None = None
    interests: list[str] = Field(default_factory=list)


class AttendanceMarkRequest(BaseModel):
    event_id: str
    verifier_id: str
    user_id: str | None = None
    scan_code: str | None = None
    verifier_location: str = Field(min_length=2, max_length=160)


class RegistrationResponse(BaseModel):
    id: str
    event_id: str
    user_id: str
    name: str
    email: str
    participant_type: ParticipantType
    attendee_code: str | None = None
    interests: list[str] = Field(default_factory=list)
    attendance_marked: bool
    issued_qr_token: str
    registered_at: datetime
    attended_at: datetime | None = None
    verified_by: str | None = None


class RegistrationListResponse(BaseModel):
    items: list[RegistrationResponse]
    total: int
