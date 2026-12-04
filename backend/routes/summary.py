"""
routes/summary.py — Blueprint for GET /api/summary

Returns aggregated KPI statistics:
  - total_registrations
  - total_states
  - total_stations
  - top_category
  - registration_delta (YoY %)
  - station_delta (YoY %)
  - category_breakdown (dict of vehicle-type counts)
"""

import logging
from flask import Blueprint, jsonify

from models import get_summary

logger = logging.getLogger(__name__)

summary_bp = Blueprint("summary", __name__)


@summary_bp.route("/api/summary", methods=["GET"])
def summary():
    """
    GET /api/summary
    Returns the top-level dashboard KPI summary.

    Response 200::

        {
          "total_registrations": 2847260,
          "total_states": 28,
          "total_stations": 12000,
          "top_category": "2-Wheeler (71.4%)",
          "registration_delta": "+38.4% vs 2023",
          "station_delta": "+22.1% vs 2023",
          "category_breakdown": {
            "2-Wheeler": 2033724,
            "3-Wheeler":  364449,
            "4-Wheeler":  375438,
            "Bus / Heavy":  73649
          }
        }
    """
    try:
        data = get_summary()
        return jsonify({"status": "ok", "data": data}), 200

    except Exception as exc:
        logger.exception("Error in /api/summary: %s", exc)
        return jsonify({
            "status":  "error",
            "message": "Failed to retrieve summary statistics.",
            "detail":  str(exc),
        }), 500
