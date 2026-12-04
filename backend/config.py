"""
config.py — Application configuration loaded from environment variables.

Copy .env.example to .env and fill in your values before running.
"""

import os
from dotenv import load_dotenv

# Load .env file from the backend directory (or parent)
load_dotenv(dotenv_path=os.path.join(os.path.dirname(__file__), ".env"))


class Config:
    """Base configuration shared by all environments."""

    # ── Flask core ──────────────────────────────────────────────────
    SECRET_KEY: str = os.environ.get("SECRET_KEY", "ev-analysis-dev-secret-key")
    DEBUG: bool = os.environ.get("FLASK_DEBUG", "false").lower() == "true"
    TESTING: bool = False

    # ── MySQL database ──────────────────────────────────────────────
    DB_HOST: str     = os.environ.get("DB_HOST", "localhost")
    DB_PORT: int     = int(os.environ.get("DB_PORT", "3306"))
    DB_USER: str     = os.environ.get("DB_USER", "root")
    DB_PASSWORD: str = os.environ.get("DB_PASSWORD", "")
    DB_NAME: str     = os.environ.get("DB_NAME", "ev_adoption_db")

    # SQLAlchemy connection string (also used by mysql-connector-python)
    SQLALCHEMY_DATABASE_URI: str = (
        f"mysql+mysqlconnector://{DB_USER}:{DB_PASSWORD}"
        f"@{DB_HOST}:{DB_PORT}/{DB_NAME}?charset=utf8mb4"
    )
    SQLALCHEMY_TRACK_MODIFICATIONS: bool = False

    # ── Connection pool ─────────────────────────────────────────────
    DB_POOL_SIZE: int    = int(os.environ.get("DB_POOL_SIZE", "5"))
    DB_POOL_TIMEOUT: int = int(os.environ.get("DB_POOL_TIMEOUT", "30"))
    DB_POOL_RECYCLE: int = int(os.environ.get("DB_POOL_RECYCLE", "1800"))

    # ── CORS ────────────────────────────────────────────────────────
    # Comma-separated list of allowed origins, e.g. "http://localhost:3000,http://127.0.0.1:5500"
    CORS_ORIGINS: list = os.environ.get(
        "CORS_ORIGINS", "http://localhost:5500,http://127.0.0.1:5500,null"
    ).split(",")

    # ── Pandas / data layer ─────────────────────────────────────────
    # Maximum rows read per query (guard against very large tables)
    MAX_ROWS: int = int(os.environ.get("MAX_ROWS", "100000"))


class DevelopmentConfig(Config):
    DEBUG = True


class ProductionConfig(Config):
    DEBUG = False


class TestingConfig(Config):
    TESTING = True
    DB_NAME = os.environ.get("TEST_DB_NAME", "ev_analysis_test")
    # Build URI explicitly using the test DB name (cannot reference self.DB_NAME
    # in a class body — Python class scope does not chain to its own attributes).
    SQLALCHEMY_DATABASE_URI: str = (
        f"mysql+mysqlconnector://{Config.DB_USER}:{Config.DB_PASSWORD}"
        f"@{Config.DB_HOST}:{Config.DB_PORT}/"
        f"{os.environ.get('TEST_DB_NAME', 'ev_analysis_test')}?charset=utf8mb4"
    )


# ── Config selector ──────────────────────────────────────────────────
_ENV_MAP = {
    "development": DevelopmentConfig,
    "production":  ProductionConfig,
    "testing":     TestingConfig,
}


def get_config() -> Config:
    """Return the config class matching FLASK_ENV (defaults to development)."""
    env = os.environ.get("FLASK_ENV", "development").lower()
    return _ENV_MAP.get(env, DevelopmentConfig)
