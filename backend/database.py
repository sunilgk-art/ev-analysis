"""
database.py — MySQL connection pool and query helpers.

Wraps mysql-connector-python in a simple pool so every route
can call `get_connection()` without worrying about lifecycle.
Pandas helpers (`query_to_df`, `execute_query`) are provided
so models.py can work entirely in DataFrames.
"""

import logging
from contextlib import contextmanager
from typing import Any

import mysql.connector
from mysql.connector import pooling, Error as MySQLError
import pandas as pd

from config import get_config

logger = logging.getLogger(__name__)

# ── Module-level pool (created once at startup) ──────────────────────
_pool: pooling.MySQLConnectionPool | None = None


def init_db(app=None) -> None:
    """
    Initialise the connection pool.
    Call this once from the Flask application factory (app.py).
    If `app` is provided, configuration is read from app.config;
    otherwise the module-level config is used directly.
    """
    global _pool
    cfg = get_config()

    pool_config = {
        "pool_name":    "ev_pool",
        "pool_size":    cfg.DB_POOL_SIZE,
        "pool_reset_session": True,
        "host":         cfg.DB_HOST,
        "port":         cfg.DB_PORT,
        "user":         cfg.DB_USER,
        "password":     cfg.DB_PASSWORD,
        "database":     cfg.DB_NAME,
        "charset":      "utf8mb4",
        "use_unicode":  True,
        "connect_timeout": cfg.DB_POOL_TIMEOUT,
        "autocommit":   True,
    }

    try:
        _pool = pooling.MySQLConnectionPool(**pool_config)
        logger.info(
            "MySQL connection pool created: host=%s db=%s pool_size=%d",
            cfg.DB_HOST, cfg.DB_NAME, cfg.DB_POOL_SIZE,
        )
    except MySQLError as exc:
        logger.error("Failed to create MySQL connection pool: %s", exc)
        raise


def _get_pool() -> pooling.MySQLConnectionPool:
    if _pool is None:
        raise RuntimeError(
            "Database pool not initialised. Call init_db() first."
        )
    return _pool


@contextmanager
def get_connection():
    """
    Context manager that yields a pooled connection and returns it
    to the pool on exit.

    Usage::

        with get_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT ...")
    """
    conn = _get_pool().get_connection()
    try:
        yield conn
    except MySQLError as exc:
        logger.error("MySQL error during query: %s", exc)
        raise
    finally:
        try:
            conn.close()          # returns connection to pool
        except Exception:
            pass


def query_to_df(sql: str, params: tuple | None = None) -> pd.DataFrame:
    """
    Execute a SELECT query and return the result as a pandas DataFrame.
    Uses dictionary cursor so column names are preserved automatically.

    Args:
        sql:    SQL SELECT statement (use %s placeholders).
        params: Optional tuple of bind parameters.

    Returns:
        pandas.DataFrame with one column per selected field.
        Returns an empty DataFrame on error (error is logged).
    """
    with get_connection() as conn:
        cursor = conn.cursor(dictionary=True)
        cursor.execute(sql, params or ())
        rows = cursor.fetchall()
        cursor.close()
    return pd.DataFrame(rows) if rows else pd.DataFrame()


def execute_query(sql: str, params: tuple | None = None) -> list[dict[str, Any]]:
    """
    Execute a query and return rows as a plain list of dicts.
    Useful when you don't need a full DataFrame.
    """
    with get_connection() as conn:
        cursor = conn.cursor(dictionary=True)
        cursor.execute(sql, params or ())
        rows = cursor.fetchall()
        cursor.close()
    return rows or []


def check_connection() -> dict[str, Any]:
    """
    Health-check helper: returns a dict with status and server info.
    Used by the /api/health endpoint.
    """
    try:
        with get_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT VERSION(), DATABASE(), NOW()")
            row = cursor.fetchone()
            cursor.close()
        return {
            "status":   "ok",
            "mysql_version": row[0] if row else "unknown",
            "database":      row[1] if row else "unknown",
            "server_time":   str(row[2]) if row else "unknown",
        }
    except Exception as exc:
        return {"status": "error", "detail": str(exc)}
