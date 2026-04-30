from fastapi import APIRouter, Depends, HTTPException, status

from app.dependencies.auth import AuthActor, get_current_actor
from app.schemas.recommendation import RecommendationResponse
from app.services.recommendation_service import RecommendationService, get_recommendation_service

router = APIRouter()


@router.get("/users/{user_id}/events", response_model=RecommendationResponse)
async def recommend_events_for_user(
    user_id: str,
    service: RecommendationService = Depends(get_recommendation_service),
    actor: AuthActor = Depends(get_current_actor),
) -> RecommendationResponse:
    if actor.role != "admin" and user_id != actor.user_id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Cannot access recommendations for another user",
        )
    return await service.recommend_events_for_user(user_id)
