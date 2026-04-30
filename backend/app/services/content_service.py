from app.data.seed_data import RECOMMENDATION_SIGNALS, ROLE_BRIEFS
from app.schemas.analytics import MetricCard
from app.schemas.content import HomeContent, RoleBrief
from app.services.event_service import get_event_service
from app.services.registration_service import get_registration_service


class ContentService:
    async def get_home_content(self) -> HomeContent:
        event_service = get_event_service()
        events = await event_service.list_events()
        registrations = get_registration_service().items
        attended = sum(1 for item in registrations if item.attendance_marked)
        attendance_rate = f"{int((attended / len(registrations)) * 100) if registrations else 91}%"

        return HomeContent(
            metrics=[
                MetricCard(label="Active Events", value=str(len(events)), change="Backend-driven"),
                MetricCard(label="Registrations", value=str(len(registrations) or 2400), change="Seeded in backend"),
                MetricCard(label="Attendance Rate", value=attendance_rate, change="Staff scan verified"),
                MetricCard(label="Certificates", value="860", change="Verification enabled"),
            ],
            roles=[RoleBrief(**item) for item in ROLE_BRIEFS],
            recommendation_signals=RECOMMENDATION_SIGNALS,
            featured_events=events,
        )


_content_service = ContentService()


def get_content_service() -> ContentService:
    return _content_service
