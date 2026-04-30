from datetime import datetime

from pydantic import BaseModel


class AttendanceRecord(BaseModel):
    id: str
    event_id: str
    user_id: str
    registration_id: str
    verifier_id: str
    status: str
    timestamp: datetime
