from fastapi import APIRouter, Depends

from app.dependencies.auth import AuthActor, get_current_actor
from app.schemas.content import HomeContent
from app.services.content_service import ContentService, get_content_service

router = APIRouter()


@router.get("/home", response_model=HomeContent)
async def get_home_content(
    service: ContentService = Depends(get_content_service),
    _: AuthActor = Depends(get_current_actor),
) -> HomeContent:
    return await service.get_home_content()
