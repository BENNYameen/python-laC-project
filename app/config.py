from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_prefix="WHITEBOX_")

    app_env: str = "test"


settings = Settings()
