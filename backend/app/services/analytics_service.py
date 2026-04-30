from app.schemas.analytics import DashboardSummary, MetricCard
from app.services.event_service import get_event_service
from app.services.registration_service import get_registration_service


class AnalyticsService:
    async def get_dashboard_summary(self) -> DashboardSummary:
        events = await get_event_service().list_events()
        registrations = get_registration_service().items
        attended = sum(1 for item in registrations if item.attendance_marked)
        attendance_rate = f"{int((attended / len(registrations)) * 100) if registrations else 0}%"

        return DashboardSummary(
            metrics=[
                MetricCard(label="Events", value=str(len(events)), change="+3 this month"),
                MetricCard(label="Registrations", value=str(len(registrations)), change="+18% weekly"),
                MetricCard(label="Attendance", value=attendance_rate, change="Live scan verified"),
            ],
            top_categories=["Hackathon", "Talk", "Cultural"],
            recommendation_notes=[
                "AI and entrepreneurship are the strongest current recommendation clusters.",
                "External registrations spike when venue and certificate details are published early.",
            ],
        )


_analytics_service = AnalyticsService()


def get_analytics_service() -> AnalyticsService:
    return _analytics_service
