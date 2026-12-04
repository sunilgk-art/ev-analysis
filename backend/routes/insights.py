"""
routes/insights.py — Blueprint for GET /api/insights

Returns auto-generated text insights derived from the data:
  - Fastest growing state
  - Top brand nationally
  - Charging infrastructure gap states
  - YoY growth headline
  - Segment with fastest growth

No query params — always returns current computed insights.
"""

import logging
from flask import Blueprint, jsonify
from models import get_insights

logger = logging.getLogger(__name__)
insights_bp = Blueprint("insights", __name__)


@insights_bp.route("/api/insights", methods=["GET"])
def insights():
    """GET /api/insights — Computed text insights from latest data."""
    try:
        data = get_insights()
        return jsonify({"status": "ok", "data": data}), 200
    except Exception as exc:
        logger.exception("Error in /api/insights: %s", exc)
        return jsonify({"status": "error", "message": "Failed to generate insights.", "detail": str(exc)}), 500
