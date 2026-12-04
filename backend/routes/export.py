"""
routes/export.py — Blueprint for GET /api/export/csv

Streams filtered EV registration data as a downloadable CSV file.
Accepts the same filter params as /api/state-analysis.

Query params (all optional):
  ?state=<name>
  ?year=<int>
  ?vehicle_type=2W|3W|4W|bus
"""

import csv
import io
import logging
from flask import Blueprint, Response, request, jsonify
from models import get_filtered_data

logger = logging.getLogger(__name__)
export_bp = Blueprint("export", __name__)

_VALID_VT = {"2W", "3W", "4W", "bus"}


@export_bp.route("/api/export/csv", methods=["GET"])
def export_csv():
    """
    GET /api/export/csv
    Returns a CSV file of filtered EV registration data.
    """
    state        = request.args.get("state",        type=str) or None
    year_raw     = request.args.get("year",         default=None)
    vehicle_type = request.args.get("vehicle_type", type=str) or None

    # Validate
    year = None
    if year_raw:
        try:
            year = int(year_raw)
            if not (2000 <= year <= 2100):
                return jsonify({"status": "error", "message": f"year out of range: {year}"}), 400
        except ValueError:
            return jsonify({"status": "error", "message": "year must be an integer"}), 400

    if vehicle_type and vehicle_type not in _VALID_VT:
        return jsonify({"status": "error", "message": f"vehicle_type must be one of {sorted(_VALID_VT)}"}), 400

    if state:
        state = " ".join(state.strip().split())

    # Fetch data (get_filtered_data requires at least one filter;
    # for export we allow all data with no filters)
    try:
        if state or year or vehicle_type:
            rows = get_filtered_data(state=state, year=year, vehicle_type=vehicle_type)
        else:
            # Full export — call get_filtered_data with a dummy get for all data
            from models import get_state_analysis
            raw = get_state_analysis()
            rows = raw  # state-level aggregated export when no filters

        if not rows:
            return jsonify({"status": "error", "message": "No data found for the given filters."}), 404

        # Build CSV in memory
        output = io.StringIO()
        fieldnames = list(rows[0].keys())
        writer = csv.DictWriter(output, fieldnames=fieldnames, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)

        # Build filename
        parts = ["ev_data"]
        if state:        parts.append(state.replace(" ", "_"))
        if year:         parts.append(str(year))
        if vehicle_type: parts.append(vehicle_type)
        filename = "_".join(parts) + ".csv"

        return Response(
            output.getvalue(),
            mimetype="text/csv",
            headers={
                "Content-Disposition": f"attachment; filename={filename}",
                "Content-Type": "text/csv; charset=utf-8",
            },
        )

    except Exception as exc:
        logger.exception("Error in /api/export/csv: %s", exc)
        return jsonify({"status": "error", "message": "Failed to export data.", "detail": str(exc)}), 500
