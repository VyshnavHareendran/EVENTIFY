from fastapi import APIRouter

from app.api.routes import analytics, content, events, health, notifications, recommendations, registrations

api_router = APIRouter()
api_router.include_router(health.router, tags=["health"])
api_router.include_router(content.router, prefix="/content", tags=["content"])
api_router.include_router(events.router, prefix="/events", tags=["events"])
api_router.include_router(registrations.router, prefix="/registrations", tags=["registrations"])
api_router.include_router(recommendations.router, prefix="/recommendations", tags=["recommendations"])
api_router.include_router(notifications.router, prefix="/notifications", tags=["notifications"])
api_router.include_router(analytics.router, prefix="/analytics", tags=["analytics"])
