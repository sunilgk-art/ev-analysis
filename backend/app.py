"""
app.py — Flask application factory for the EV Adoption Analysis System.

Usage::

    # Development (auto-reload)
    python app.py

    # Production (via gunicorn)
    gunicorn -w 4 -b 0.0.0.0:5000 "app:create_app()"

Environment variables are loaded from backend/.env
See README.md for full setup instructions.
"""

import logging
import os
import sys

from flask import Flask, jsonify
from flask_cors import CORS

from config import get_config
from database import init_db, check_connection

# ── Route blueprints ─────────────────────────────────────────────────
from routes.summary           import summary_bp
from routes.states            import states_bp
from routes.years             import years_bp
from routes.ev_growth         import ev_growth_bp
from routes.state_analysis    import state_analysis_bp
from routes.vehicle_types     import vehicle_types_bp
from routes.charging_stations import charging_stations_bp
from routes.top_states        import top_states_bp
from routes.filter_data       import filter_data_bp
from routes.brand_analysis    import brand_analysis_bp
from routes.prediction        import prediction_bp
from routes.insights          import insights_bp
from routes.export            import export_bp
from routes.import_data       import import_data_bp


# ── Logging setup ────────────────────────────────────────────────────
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
    handlers=[
        logging.StreamHandler(sys.stdout),
    ],
)
logger = logging.getLogger(__name__)


def create_app(config_override=None) -> Flask:
    """
    Application factory.

    Args:
        config_override: Optional Config subclass to use instead of
                         the environment-driven default.

    Returns:
        Configured Flask application instance.
    """
    app = Flask(__name__)

    # ── Load configuration ───────────────────────────────────────
    cfg = config_override or get_config()
    app.config.from_object(cfg)

    # ── CORS ─────────────────────────────────────────────────────
    # Allow the HTML frontend (opened as a file or served locally)
    # to call these APIs.  Origins are configured via CORS_ORIGINS
    # in .env, e.g. "http://localhost:5500,http://127.0.0.1:5500,null"
    CORS(
        app,
        resources={r"/api/*": {"origins": cfg.CORS_ORIGINS}},
        supports_credentials=False,
    )

    # ── Database ─────────────────────────────────────────────────
    try:
        init_db(app)
    except Exception as exc:
        logger.warning(
            "Database pool initialisation failed: %s — "
            "API endpoints that require the DB will return 500 until "
            "a valid MySQL connection is available.",
            exc,
        )

    # ── Register blueprints ──────────────────────────────────────
    for bp in [
        summary_bp,
        states_bp,
        years_bp,
        ev_growth_bp,
        state_analysis_bp,
        vehicle_types_bp,
        charging_stations_bp,
        top_states_bp,
        filter_data_bp,
        brand_analysis_bp,
        prediction_bp,
        insights_bp,
        export_bp,
        import_data_bp,
    ]:
        app.register_blueprint(bp)

    # ── Health-check endpoint ────────────────────────────────────
    @app.route("/api/health", methods=["GET"])
    def health():
        """
        GET /api/health
        Returns Flask + MySQL health status.
        Used by the frontend api.js probe() call.
        """
        db_info = check_connection()
        status_code = 200 if db_info.get("status") == "ok" else 503
        return jsonify({
            "app":      "EV Adoption Analysis API",
            "version":  "1.0.0",
            "database": db_info,
        }), status_code

    # ── Root redirect ────────────────────────────────────────────
    @app.route("/", methods=["GET"])
    def index():
        return jsonify({
            "message": "EV Adoption Analysis API — see /api/health for status.",
            "endpoints": [
                "GET /api/health",
                "GET /api/summary",
                "GET /api/states",
                "GET /api/years",
                "GET /api/ev-growth",
                "GET /api/state-analysis[?state&year&vehicle_type]",
                "GET /api/vehicle-types[?state&year]",
                "GET /api/charging-stations[?state]",
                "GET /api/top-states[?limit]",
                "GET /api/filter?state=&year=&vehicle_type=",
                "GET /api/brand-analysis[?category&state&year&limit]",
                "GET /api/prediction[?horizon&state&category]",
                "GET /api/insights",
                "GET /api/export/csv[?state&year&vehicle_type]",
                "POST /api/import (multipart: file, table, source)",
            ],
        }), 200

    # ── Global error handlers ─────────────────────────────────────
    @app.errorhandler(404)
    def not_found(err):
        return jsonify({"status": "error", "message": "Endpoint not found."}), 404

    @app.errorhandler(405)
    def method_not_allowed(err):
        return jsonify({"status": "error", "message": "Method not allowed."}), 405

    @app.errorhandler(500)
    def internal_error(err):
        logger.error("Unhandled 500: %s", err)
        return jsonify({"status": "error", "message": "Internal server error."}), 500

    logger.info(
        "Flask app ready | debug=%s | CORS origins=%s",
        cfg.DEBUG, cfg.CORS_ORIGINS,
    )
    return app


# ── Dev server entry-point ───────────────────────────────────────────
if __name__ == "__main__":
    application = create_app()
    port = int(os.environ.get("PORT", 5000))
    application.run(host="0.0.0.0", port=port, debug=get_config().DEBUG)
