from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    APP_NAME: str = "RCLOS"
    APP_ENV: str = "development"
    FIREBASE_CREDENTIALS_PATH: str = "firebase_credentials.json"
    GEMINI_API_KEY: str = ""

    class Config:
        env_file = ".env"


settings = Settings()
