"""
routes/ev_growth.py — Blueprint for GET /api/ev-growth

Year-wise EV adoption with Year-over-Year (YoY) percentage change.
No query parameters needed; full trend data is always returned.
"""

import logging
from flask import Blueprint, jsonify

from models import get_ev_growth

logger = logging.getLogger(__name__)

ev_growth_bp = Blueprint("ev_growth", __name__)


@ev_growth_bp.route("/api/ev-growth", methods=["GET"])
def ev_growth():
    """
    GET /api/ev-growth
    Returns year-wise total EV registrations and YoY growth rate.

    Response 200::

        {
          "status": "ok",
          "data": [
            {"year": 2019, "total_ev": 155842, "yoy_pct": 0.0},
            {"year": 2020, "total_ev": 213480, "yoy_pct": 36.99},
            {"year": 2021, "total_ev": 328640, "yoy_pct": 53.95},
            {"year": 2022, "total_ev": 714820, "yoy_pct": 117.5},
            {"year": 2023, "total_ev": 1526480,"yoy_pct": 113.54},
            {"year": 2024, "total_ev": 2847260,"yoy_pct": 86.52}
          ]
        }
    """
    try:
        data = get_ev_growth()
        return jsonify({"status": "ok", "data": data}), 200

    except Exception as exc:
        logger.exception("Error in /api/ev-growth: %s", exc)
        return jsonify({
            "status":  "error",
            "message": "Failed to retrieve EV growth data.",
            "detail":  str(exc),
        }), 500
