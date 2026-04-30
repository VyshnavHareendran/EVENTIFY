from pydantic import BaseModel


class MetricCard(BaseModel):
    label: str
    value: str
    change: str


class DashboardSummary(BaseModel):
    metrics: list[MetricCard]
    top_categories: list[str]
    recommendation_notes: list[str]
