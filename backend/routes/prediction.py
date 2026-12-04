"""
routes/prediction.py — Blueprint for GET /api/prediction

Generates future EV adoption projections using historical data.
Uses linear regression via numpy (no extra ML libs needed).

Optional query params:
  ?horizon=<int>   years ahead to project (1–10, default 3)
  ?state=<name>    limit to a single state
  ?category=<str>  vehicle category
"""

import logging
from flask import Blueprint, jsonify, request
from models import get_ev_prediction

logger = logging.getLogger(__name__)
prediction_bp = Blueprint("prediction", __name__)


@prediction_bp.route("/api/prediction", methods=["GET"])
def prediction():
    """
    GET /api/prediction
    Returns historical trend + projected future EV registrations.
    """
    horizon_raw = request.args.get("horizon", default="3")
    state       = request.args.get("state",    type=str) or None
    category    = request.args.get("category", type=str) or None

    try:
        horizon = int(horizon_raw)
        horizon = max(1, min(horizon, 10))
    except ValueError:
        return jsonify({"status": "error", "message": "horizon must be an integer 1–10"}), 400

    if state:
        state = " ".join(state.strip().split())

    try:
        data = get_ev_prediction(horizon=horizon, state=state, category=category)
        return jsonify({
            "status": "ok",
            "horizon_years": horizon,
            "filters_applied": {"state": state, "category": category},
            "data": data,
        }), 200
    except Exception as exc:
        logger.exception("Error in /api/prediction: %s", exc)
        return jsonify({"status": "error", "message": "Failed to generate prediction.", "detail": str(exc)}), 500
