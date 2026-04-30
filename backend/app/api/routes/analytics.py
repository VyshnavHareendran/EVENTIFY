from fastapi import APIRouter, Depends

from app.dependencies.auth import AuthActor, require_admin
from app.schemas.analytics import DashboardSummary
from app.services.analytics_service import AnalyticsService, get_analytics_service

router = APIRouter()


@router.get("/dashboard", response_model=DashboardSummary)
async def dashboard_summary(
    service: AnalyticsService = Depends(get_analytics_service),
    _: AuthActor = Depends(require_admin),
) -> DashboardSummary:
    return await service.get_dashboard_summary()
