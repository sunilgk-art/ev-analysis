"""
routes/charging_stations.py — Blueprint for GET /api/charging-stations

Returns charging station statistics:
  by_state — top-10 states ranked by station count
  by_type  — distribution by charger type (AC Slow, DC Fast, etc.)
  total    — grand total stations

Optional query parameter:
  ?state=<name>  — restrict by_state data to a single state
"""

import logging
from flask import Blueprint, jsonify, request

from models import get_charging_stations

logger = logging.getLogger(__name__)

charging_stations_bp = Blueprint("charging_stations", __name__)


@charging_stations_bp.route("/api/charging-stations", methods=["GET"])
def charging_stations():
    """
    GET /api/charging-stations

    Optional query params:
      state — exact state name

    Response 200::

        {
          "status": "ok",
          "data": {
            "total": 12000,
            "by_state": [
              {"state": "Maharashtra", "count": 1842},
              {"state": "Delhi",       "count": 1620},
              ...
            ],
            "by_type": [
              {"type": "AC Slow (Type 2)",  "count": 5820},
              {"type": "DC Fast (CCS)",     "count": 3240},
              ...
            ]
          }
        }
    """
    state = request.args.get("state", type=str) or None
    if state:
        state = " ".join(state.strip().split())

    try:
        data = get_charging_stations(state=state)
        return jsonify({"status": "ok", "data": data}), 200

    except Exception as exc:
        logger.exception("Error in /api/charging-stations: %s", exc)
        return jsonify({
            "status":  "error",
            "message": "Failed to retrieve charging station data.",
            "detail":  str(exc),
        }), 500
