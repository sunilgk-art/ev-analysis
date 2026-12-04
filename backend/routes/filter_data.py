"""
routes/filter_data.py — Blueprint for GET /api/filter

Generic filtered query that the frontend uses when any combination
of state + year + vehicle_type is selected.

Query parameters (all optional):
  ?state=<name>
  ?year=<int>
  ?vehicle_type=2W|3W|4W|bus
"""

import logging
from flask import Blueprint, jsonify, request

from models import get_filtered_data

logger = logging.getLogger(__name__)

filter_data_bp = Blueprint("filter_data", __name__)

_VALID_VT = {"2W", "3W", "4W", "bus"}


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


@filter_data_bp.route("/api/filter", methods=["GET"])
def filter_data():
    """
    GET /api/filter
    Returns raw per-state/year EV rows matching the given filters.

    Optional query params:
      state        — exact state name
      year         — four-digit integer
      vehicle_type — one of: 2W, 3W, 4W, bus

    Response 200::

        {
          "status": "ok",
          "count":  42,
          "filters_applied": {
            "state": "Karnataka",
            "year": 2023,
            "vehicle_type": "2W"
          },
          "data": [
            {
              "state": "Karnataka",
              "year": 2023,
              "total_ev": 95430,
              "two_wheeler": 68709,
              "three_wheeler": 12195,
              "four_wheeler": 12596,
              "bus_heavy": 1930
            }
          ]
        }

    Response 400 (bad input)::

        {"status": "error", "message": "vehicle_type must be one of ..."}
    """
    state        = request.args.get("state",        type=str) or None
    year_raw     = request.args.get("year",         default=None)
    vehicle_type = request.args.get("vehicle_type", type=str) or None

    # ── Validate inputs ─────────────────────────────────────────
    year, year_err = _validate_year(year_raw)
    if year_err:
        return jsonify({"status": "error", "message": year_err}), 400

    if vehicle_type and vehicle_type not in _VALID_VT:
        return jsonify({
            "status":  "error",
            "message": f"vehicle_type must be one of {sorted(_VALID_VT)}, got '{vehicle_type}'",
        }), 400

    if state:
        state = " ".join(state.strip().split())

    # Require at least one filter to avoid dumping the whole table
    if not any([state, year, vehicle_type]):
        return jsonify({
            "status":  "error",
            "message": "Provide at least one filter: state, year, or vehicle_type.",
        }), 400

    try:
        data = get_filtered_data(
            state=state,
            year=year,
            vehicle_type=vehicle_type,
        )
        return jsonify({
            "status": "ok",
            "count":  len(data),
            "filters_applied": {
                "state":        state,
                "year":         year,
                "vehicle_type": vehicle_type,
            },
            "data": data,
        }), 200

    except Exception as exc:
        logger.exception("Error in /api/filter: %s", exc)
        return jsonify({
            "status":  "error",
            "message": "Failed to filter EV data.",
            "detail":  str(exc),
        }), 500
