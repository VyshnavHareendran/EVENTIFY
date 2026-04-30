from pydantic import BaseModel, Field

from app.schemas.event import EventResponse


class RecommendedEvent(BaseModel):
    event: EventResponse
    score: float = Field(ge=0, le=1)
    reasons: list[str] = Field(default_factory=list)


class RecommendationResponse(BaseModel):
    user_id: str
    items: list[RecommendedEvent]
    total: int
