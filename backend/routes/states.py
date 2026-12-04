"""
routes/states.py — Blueprint for GET /api/states

Returns the sorted list of all state names present in the database.
Used to populate the State filter dropdown on the frontend.
"""

import logging
from flask import Blueprint, jsonify

from models import get_states

logger = logging.getLogger(__name__)

states_bp = Blueprint("states", __name__)


@states_bp.route("/api/states", methods=["GET"])
def states():
    """
    GET /api/states
    Returns all unique state names as a sorted list.

    Response 200::

        {
          "status": "ok",
          "data": ["Andhra Pradesh", "Assam", "Bihar", ...]
        }
    """
    try:
        data = get_states()
        return jsonify({"status": "ok", "data": data}), 200

    except Exception as exc:
        logger.exception("Error in /api/states: %s", exc)
        return jsonify({
            "status":  "error",
            "message": "Failed to retrieve states list.",
            "detail":  str(exc),
        }), 500
