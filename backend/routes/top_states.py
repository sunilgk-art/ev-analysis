"""
routes/top_states.py — Blueprint for GET /api/top-states

Returns the top N states ranked by cumulative EV registrations.

Optional query parameter:
  ?limit=<int>  — number of states to return (default 10, max 28)
"""

import logging
from flask import Blueprint, jsonify, request

from models import get_top_states

logger = logging.getLogger(__name__)

top_states_bp = Blueprint("top_states", __name__)

_DEFAULT_LIMIT = 10
_MAX_LIMIT     = 28


@top_states_bp.route("/api/top-states", methods=["GET"])
def top_states():
    """
    GET /api/top-states
    Top N EV-adopting states.

    Optional query params:
      limit — integer between 1 and 28 (default 10)

    Response 200::

        {
          "status": "ok",
          "limit":  10,
          "data": [
            {
              "rank": 1,
              "state": "Uttar Pradesh",
              "total_ev": 621540,
              "share_pct": 21.83,
              "yoy_growth": 42.3
            },
            ...
          ]
        }

    Response 400 (bad input)::

        {"status": "error", "message": "limit must be an integer between 1 and 28"}
    """
    limit_raw = request.args.get("limit", default=str(_DEFAULT_LIMIT))

    # ── Validate limit ───────────────────────────────────────────
    try:
        limit = int(limit_raw)
    except ValueError:
        return jsonify({
            "status":  "error",
            "message": f"limit must be an integer between 1 and {_MAX_LIMIT}",
        }), 400

    if not (1 <= limit <= _MAX_LIMIT):
        return jsonify({
            "status":  "error",
            "message": f"limit must be between 1 and {_MAX_LIMIT}, got {limit}",
        }), 400

    try:
        data = get_top_states(limit=limit)
        return jsonify({
            "status": "ok",
            "limit":  limit,
            "data":   data,
        }), 200

    except Exception as exc:
        logger.exception("Error in /api/top-states: %s", exc)
        return jsonify({
            "status":  "error",
            "message": "Failed to retrieve top states data.",
            "detail":  str(exc),
        }), 500
