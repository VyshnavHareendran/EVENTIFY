from pydantic import BaseModel

from app.schemas.analytics import MetricCard
from app.schemas.event import EventResponse


class RoleBrief(BaseModel):
    title: str
    subtitle: str
    metrics: list[str]


class HomeContent(BaseModel):
    metrics: list[MetricCard]
    roles: list[RoleBrief]
    recommendation_signals: list[str]
    featured_events: list[EventResponse]
