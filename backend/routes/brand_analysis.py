"""
routes/brand_analysis.py — Blueprint for GET /api/brand-analysis

Returns EV brand popularity rankings and market share.

Optional query params:
  ?category=Two-Wheeler|Three-Wheeler|Four-Wheeler|Bus
  ?state=<name>
  ?year=<int>
  ?limit=<int>  (default 15)
"""

import logging
from flask import Blueprint, jsonify, request
from models import get_brand_analysis

logger = logging.getLogger(__name__)
brand_analysis_bp = Blueprint("brand_analysis", __name__)


@brand_analysis_bp.route("/api/brand-analysis", methods=["GET"])
def brand_analysis():
    """
    GET /api/brand-analysis
    Brand popularity with market share, state presence, and YoY trend.
    """
    category = request.args.get("category", type=str) or None
    state    = request.args.get("state",    type=str) or None
    year_raw = request.args.get("year",     default=None)
    limit_raw = request.args.get("limit",   default="15")

    # Validate year
    year = None
    if year_raw:
        try:
            year = int(year_raw)
            if not (2000 <= year <= 2100):
                return jsonify({"status": "error", "message": f"year out of range: {year}"}), 400
        except ValueError:
            return jsonify({"status": "error", "message": f"year must be integer, got '{year_raw}'"}), 400

    # Validate limit
    try:
        limit = int(limit_raw)
        limit = max(1, min(limit, 50))
    except ValueError:
        limit = 15

    if state:
        state = " ".join(state.strip().split())

    try:
        data = get_brand_analysis(category=category, state=state, year=year, limit=limit)
        return jsonify({
            "status": "ok",
            "filters_applied": {"category": category, "state": state, "year": year},
            "data": data,
        }), 200
    except Exception as exc:
        logger.exception("Error in /api/brand-analysis: %s", exc)
        return jsonify({"status": "error", "message": "Failed to retrieve brand analysis.", "detail": str(exc)}), 500
