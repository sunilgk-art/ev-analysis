"""
routes/years.py — Blueprint for GET /api/years

Returns all available registration years in ascending order.
Used to populate the Year filter dropdown on the frontend.
"""

import logging
from flask import Blueprint, jsonify

from models import get_years

logger = logging.getLogger(__name__)

years_bp = Blueprint("years", __name__)


@years_bp.route("/api/years", methods=["GET"])
def years():
    """
    GET /api/years
    Returns all unique years available in the dataset.

    Response 200::

        {
          "status": "ok",
          "data": [2019, 2020, 2021, 2022, 2023, 2024]
        }
    """
    try:
        data = get_years()
        return jsonify({"status": "ok", "data": data}), 200

    except Exception as exc:
        logger.exception("Error in /api/years: %s", exc)
        return jsonify({
            "status":  "error",
            "message": "Failed to retrieve years list.",
            "detail":  str(exc),
        }), 500
