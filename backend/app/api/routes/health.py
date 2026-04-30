from fastapi import APIRouter

from app.core.firebase import firebase_status

router = APIRouter()


@router.get("/health")
async def health_check() -> dict[str, str]:
    return {
        "status": "ok",
        "firebase": firebase_status(),
    }
