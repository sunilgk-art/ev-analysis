"""
routes/state_analysis.py — Blueprint for GET /api/state-analysis

State-wise EV adoption data with optional filtering.

Query parameters (all optional):
  ?state=<name>          — filter to a single state
  ?year=<int>            — filter to a specific year
  ?vehicle_type=2W|3W|4W|bus  — project counts to that category

If no parameters are provided, all states and all years are aggregated.
"""

import logging
from flask import Blueprint, jsonify, request

from models import get_state_analysis

logger = logging.getLogger(__name__)

state_analysis_bp = Blueprint("state_analysis", __name__)

# Valid vehicle type codes accepted as query parameter
_VALID_VT = {"2W", "3W", "4W", "bus"}


def _validate_year(raw: str | None) -> tuple[int | None, str | None]:
    """Return (int_year, None) or (None, error_message)."""
    if raw is None:
        return None, None
    try:
        y = int(raw)
        if not (2000 <= y <= 2100):
            return None, f"year must be between 2000 and 2100, got {y}"
        return y, None
    except ValueError:
        return None, f"year must be an integer, got '{raw}'"


@state_analysis_bp.route("/api/state-analysis", methods=["GET"])
def state_analysis():
    """
    GET /api/state-analysis
    State-wise EV adoption with optional filters.

    Optional query params:
      state        — exact state name (case-sensitive)
      year         — four-digit integer
      vehicle_type — one of: 2W, 3W, 4W, bus

    Response 200::

        {
          "status": "ok",
          "count":  28,
          "filters_applied": {"state": null, "year": null, "vehicle_type": null},
          "data": [
            {
              "state": "Uttar Pradesh",
              "total_ev": 621540,
              "two_wheeler": 509663,
              "three_wheeler": 79557,
              "four_wheeler": 81402,
              "bus_heavy": 16154,
              "charging_stations": 840,
              "yoy_growth": 42.3
            },
            ...
          ]
        }

    Response 400 (bad input)::

        {"status": "error", "message": "year must be an integer, got 'abc'"}
    """
    state        = request.args.get("state",        type=str) or None
    year_raw     = request.args.get("year",         default=None)
    vehicle_type = request.args.get("vehicle_type", type=str) or None

    # ── Input validation ────────────────────────────────────────
    year, year_err = _validate_year(year_raw)
    if year_err:
        return jsonify({"status": "error", "message": year_err}), 400

    if vehicle_type and vehicle_type not in _VALID_VT:
        return jsonify({
            "status":  "error",
            "message": f"vehicle_type must be one of {sorted(_VALID_VT)}, got '{vehicle_type}'",
        }), 400

    # ── Sanitise state name (strip, collapse whitespace) ────────
    if state:
        state = " ".join(state.strip().split())

    try:
        data = get_state_analysis(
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
        logger.exception("Error in /api/state-analysis: %s", exc)
        return jsonify({
            "status":  "error",
            "message": "Failed to retrieve state analysis data.",
            "detail":  str(exc),
        }), 500
