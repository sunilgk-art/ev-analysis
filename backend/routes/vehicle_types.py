"""
routes/vehicle_types.py — Blueprint for GET /api/vehicle-types

Returns the distribution of EV registrations by vehicle category.

Optional query parameters:
  ?state=<name>  — restrict to a single state
  ?year=<int>    — restrict to a specific year
"""

import logging
from flask import Blueprint, jsonify, request

from models import get_vehicle_types

logger = logging.getLogger(__name__)

vehicle_types_bp = Blueprint("vehicle_types", __name__)


def _validate_year(raw):
    if raw is None:
        return None, None
    try:
        y = int(raw)
        if not (2000 <= y <= 2100):
            return None, f"year must be between 2000 and 2100, got {y}"
        return y, None
    except ValueError:
        return None, f"year must be an integer, got '{raw}'"


@vehicle_types_bp.route("/api/vehicle-types", methods=["GET"])
def vehicle_types():
    """
    GET /api/vehicle-types
    Vehicle-category distribution (count + percentage share).

    Optional query params:
      state — exact state name
      year  — four-digit integer

    Response 200::

        {
          "status": "ok",
          "filters_applied": {"state": null, "year": null},
          "data": [
            {"type": "2-Wheeler",   "count": 2033724, "percentage": 71.43},
            {"type": "3-Wheeler",   "count":  364449, "percentage": 12.80},
            {"type": "4-Wheeler",   "count":  375438, "percentage": 13.19},
            {"type": "Bus / Heavy", "count":   73649, "percentage":  2.59}
          ]
        }
    """
    state    = request.args.get("state", type=str) or None
    year_raw = request.args.get("year",  default=None)

    year, year_err = _validate_year(year_raw)
    if year_err:
        return jsonify({"status": "error", "message": year_err}), 400

    if state:
        state = " ".join(state.strip().split())

    try:
        data = get_vehicle_types(state=state, year=year)
        return jsonify({
            "status": "ok",
            "filters_applied": {"state": state, "year": year},
            "data": data,
        }), 200

    except Exception as exc:
        logger.exception("Error in /api/vehicle-types: %s", exc)
        return jsonify({
            "status":  "error",
            "message": "Failed to retrieve vehicle type data.",
            "detail":  str(exc),
        }), 500
