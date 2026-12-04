"""
db_config.py — Flask database configuration for ev_adoption_db.

Drop this file into your project root (alongside app.py) or import it
from config.py.  It reads every credential from environment variables /
the .env file — no hardcoded secrets.

Usage in app.py::

    from db_config import get_db_uri, get_pool_kwargs

    app.config["SQLALCHEMY_DATABASE_URI"] = get_db_uri()

Or use it stand-alone with mysql-connector-python::

    from db_config import get_connector_config
    import mysql.connector

    conn = mysql.connector.connect(**get_connector_config())
"""

import os
from dotenv import load_dotenv

# Load .env from the directory that contains this file
_BASE_DIR = os.path.dirname(os.path.abspath(__file__))
load_dotenv(dotenv_path=os.path.join(_BASE_DIR, ".env"))


# ── Read environment variables ─────────────────────────────────────────────────
DB_HOST     = os.environ.get("DB_HOST",     "localhost")
DB_PORT     = int(os.environ.get("DB_PORT", "3306"))
DB_USER     = os.environ.get("DB_USER",     "root")
DB_PASSWORD = os.environ.get("DB_PASSWORD", "")
DB_NAME     = os.environ.get("DB_NAME",     "ev_adoption_db")   # ← new DB name

POOL_SIZE    = int(os.environ.get("DB_POOL_SIZE",    "5"))
POOL_TIMEOUT = int(os.environ.get("DB_POOL_TIMEOUT", "30"))
POOL_RECYCLE = int(os.environ.get("DB_POOL_RECYCLE", "1800"))


# ── 1. SQLAlchemy connection URI ───────────────────────────────────────────────
def get_db_uri() -> str:
    """
    Returns a SQLAlchemy-compatible MySQL URI.

    Example output::

        mysql+mysqlconnector://root:secret@localhost:3306/ev_adoption_db?charset=utf8mb4
    """
    return (
        f"mysql+mysqlconnector://{DB_USER}:{DB_PASSWORD}"
        f"@{DB_HOST}:{DB_PORT}/{DB_NAME}?charset=utf8mb4"
    )


# ── 2. mysql-connector-python pool kwargs ─────────────────────────────────────
def get_pool_kwargs() -> dict:
    """
    Returns keyword arguments for mysql.connector.pooling.MySQLConnectionPool.

    Example::

        from mysql.connector import pooling
        pool = pooling.MySQLConnectionPool(**get_pool_kwargs())
    """
    return {
        "pool_name":          "ev_adoption_pool",
        "pool_size":          POOL_SIZE,
        "pool_reset_session": True,
        "host":               DB_HOST,
        "port":               DB_PORT,
        "user":               DB_USER,
        "password":           DB_PASSWORD,
        "database":           DB_NAME,
        "charset":            "utf8mb4",
        "use_unicode":        True,
        "connect_timeout":    POOL_TIMEOUT,
        "autocommit":         True,
    }


# ── 3. mysql-connector-python single-connection kwargs ────────────────────────
def get_connector_config() -> dict:
    """
    Returns keyword arguments for a plain mysql.connector.connect() call.
    Useful for scripts that don't need a pool (e.g. schema import, one-off queries).

    Example::

        import mysql.connector
        conn = mysql.connector.connect(**get_connector_config())
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM ev_registrations LIMIT 5")
        rows = cursor.fetchall()
        conn.close()
    """
    return {
        "host":          DB_HOST,
        "port":          DB_PORT,
        "user":          DB_USER,
        "password":      DB_PASSWORD,
        "database":      DB_NAME,
        "charset":       "utf8mb4",
        "use_unicode":   True,
        "connect_timeout": POOL_TIMEOUT,
        "autocommit":    True,
    }


# ── 4. Flask app configuration dict ───────────────────────────────────────────
def get_flask_db_config() -> dict:
    """
    Returns a dict suitable for Flask app.config.update().

    Example::

        app = Flask(__name__)
        app.config.update(get_flask_db_config())
    """
    return {
        "SQLALCHEMY_DATABASE_URI":        get_db_uri(),
        "SQLALCHEMY_TRACK_MODIFICATIONS": False,
        "SQLALCHEMY_POOL_SIZE":           POOL_SIZE,
        "SQLALCHEMY_POOL_TIMEOUT":        POOL_TIMEOUT,
        "SQLALCHEMY_POOL_RECYCLE":        POOL_RECYCLE,
        "SQLALCHEMY_ENGINE_OPTIONS": {
            "pool_pre_ping": True,          # test connection before using it
        },
    }


# ── 5. Quick connectivity test ─────────────────────────────────────────────────
def test_connection() -> bool:
    """
    Attempts a simple connection and SELECT 1.
    Returns True on success, prints the error and returns False on failure.

    Usage::

        python db_config.py
    """
    try:
        import mysql.connector
        conn = mysql.connector.connect(**get_connector_config())
        cur  = conn.cursor()
        cur.execute("SELECT DATABASE(), VERSION(), NOW()")
        row  = cur.fetchone()
        cur.close()
        conn.close()
        print(f"[OK]  Connected to: {row[0]}  |  MySQL {row[1]}  |  {row[2]}")
        return True
    except Exception as exc:
        print(f"[ERR] Connection failed: {exc}")
        return False


# ── Entry point: run as script to verify credentials ──────────────────────────
if __name__ == "__main__":
    print("Testing MySQL connection …")
    print(f"  Host:     {DB_HOST}:{DB_PORT}")
    print(f"  User:     {DB_USER}")
    print(f"  Database: {DB_NAME}")
    print()
    test_connection()
