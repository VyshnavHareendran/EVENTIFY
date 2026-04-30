from collections import Counter

from app.schemas.event import EventResponse
from app.schemas.recommendation import RecommendedEvent, RecommendationResponse
from app.services.event_service import get_event_service
from app.services.registration_service import get_registration_service


class RecommendationService:
    async def recommend_events_for_user(self, user_id: str) -> RecommendationResponse:
        event_service = get_event_service()
        registration_service = get_registration_service()

        events = await event_service.list_events()
        registrations = registration_service.find_by_user(user_id)
        registered_event_ids = {item.event_id for item in registrations}
        event_by_id = {event.id: event for event in events}

        interest_weights = Counter[str]()
        for registration in registrations:
            weight = 3 if registration.attendance_marked else 2
            event = event_by_id.get(registration.event_id)
            if event is not None:
                interest_weights[_normalize(event.category)] += weight
                interest_weights.update({_normalize(tag): weight for tag in event.tags})

            for interest in registration.interests:
                interest_weights[_normalize(interest)] += 1

        candidates = [
            self._score_event(event, interest_weights)
            for event in events
            if event.id not in registered_event_ids and not event.is_completed
        ]
        ranked = sorted(
            [item for item in candidates if item.score > 0],
            key=lambda item: item.score,
            reverse=True,
        )

        if not ranked:
            ranked = [
                RecommendedEvent(
                    event=event,
                    score=round(event.recommended_score, 2),
                    reasons=["Popular event while your activity profile is still growing."],
                )
                for event in sorted(events, key=lambda item: item.recommended_score, reverse=True)
                if event.id not in registered_event_ids and not event.is_completed
            ]

        return RecommendationResponse(user_id=user_id, items=ranked, total=len(ranked))

    def _score_event(self, event: EventResponse, interest_weights: Counter[str]) -> RecommendedEvent:
        reasons: list[str] = []
        if not interest_weights:
            return RecommendedEvent(event=event, score=0, reasons=reasons)

        event_terms = [_normalize(event.category), *[_normalize(tag) for tag in event.tags]]
        matched_weight = 0
        total_weight = sum(interest_weights.values())

        for term in event_terms:
            weight = interest_weights.get(term, 0)
            if weight > 0:
                matched_weight += weight
                reasons.append(f"Matches your past interest in {term}.")

        if matched_weight == 0:
            return RecommendedEvent(event=event, score=0, reasons=reasons)

        availability_boost = max(0, event.capacity - event.registered_count) / event.capacity
        base_score = matched_weight / total_weight
        score = min(1, (base_score * 0.75) + (event.recommended_score * 0.15) + (availability_boost * 0.10))

        if event.registered_count < event.capacity:
            reasons.append("Seats are still available.")

        return RecommendedEvent(event=event, score=round(score, 2), reasons=reasons[:3])


def _normalize(value: str) -> str:
    return value.strip().lower()


_recommendation_service = RecommendationService()


def get_recommendation_service() -> RecommendationService:
    return _recommendation_service
