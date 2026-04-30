from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class EventBase(BaseModel):
    title: str = Field(min_length=4, max_length=120)
    summary: str = Field(min_length=8, max_length=240)
    description: str = Field(min_length=12, max_length=1000)
    venue: str = Field(min_length=2, max_length=120)
    category: str = Field(min_length=2, max_length=40)
    starts_at: datetime
    capacity: int = Field(gt=0, le=10000)
    tags: list[str] = Field(default_factory=list)
    gradient_colors: list[int] = Field(default_factory=list)


class EventCreate(EventBase):
    created_by: str


class EventResponse(EventBase):
    model_config = ConfigDict(from_attributes=True)

    id: str
    registered_count: int = 0
    is_completed: bool = False
    recommended_score: float = 0.0


class EventListResponse(BaseModel):
    items: list[EventResponse]
    total: int
