from functools import lru_cache

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "EVENTIFY+ API"
    api_prefix: str = "/api/v1"
    environment: str = "development"
    debug: bool = True
    allowed_origins: list[str] = Field(default_factory=lambda: ["*"])
    firebase_project_id: str | None = None
    firebase_credentials_path: str | None = None
    use_mock_data: bool = True

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
    )


@lru_cache
def get_settings() -> Settings:
    return Settings()
