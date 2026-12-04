"""
routes/import_data.py — Blueprint for POST /api/import

Accepts a CSV file upload, validates and cleans it with Pandas,
then bulk-inserts into ev_registrations or charging_stations.

Endpoint: POST /api/import
Form data:
  file       — CSV file (multipart/form-data)
  table      — "ev_registrations" | "charging_stations"
  source     — optional provenance string (default "Upload")
"""

import logging
import os
import tempfile
from flask import Blueprint, jsonify, request
from data_importer import import_ev_csv, import_charging_csv, CSVImportError

logger = logging.getLogger(__name__)
import_data_bp = Blueprint("import_data", __name__)

_ALLOWED_EXTENSIONS = {"csv"}
_MAX_FILE_MB = 50


def _allowed(filename: str) -> bool:
    return "." in filename and filename.rsplit(".", 1)[1].lower() in _ALLOWED_EXTENSIONS


@import_data_bp.route("/api/import", methods=["POST"])
def import_data():
    """
    POST /api/import
    Upload a CSV and import it into the database.

    Form fields:
      file  — CSV file
      table — "ev_registrations" or "charging_stations"
      source — data provenance label (optional, default "Upload")

    Response 200::
        {
          "status": "ok",
          "table": "ev_registrations",
          "rows_imported": 1234,
          "rows_skipped":  12,
          "warnings": ["...", "..."]
        }
    """
    # ── Validate file presence ──────────────────────────────────
    if "file" not in request.files:
        return jsonify({"status": "error", "message": "No file part in request."}), 400

    file = request.files["file"]
    if file.filename == "":
        return jsonify({"status": "error", "message": "No file selected."}), 400

    if not _allowed(file.filename):
        return jsonify({"status": "error", "message": "Only CSV files are accepted."}), 400

    # Size guard
    file.seek(0, 2)
    size_mb = file.tell() / (1024 * 1024)
    file.seek(0)
    if size_mb > _MAX_FILE_MB:
        return jsonify({
            "status": "error",
            "message": f"File too large ({size_mb:.1f} MB). Maximum allowed: {_MAX_FILE_MB} MB."
        }), 413

    table  = request.form.get("table",  "ev_registrations").strip()
    source = request.form.get("source", "Upload").strip() or "Upload"

    if table not in ("ev_registrations", "charging_stations"):
        return jsonify({
            "status": "error",
            "message": "table must be 'ev_registrations' or 'charging_stations'."
        }), 400

    # ── Save to temp file and import ────────────────────────────
    suffix = ".csv"
    try:
        with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as tmp:
            file.save(tmp.name)
            tmp_path = tmp.name

        if table == "ev_registrations":
            result = import_ev_csv(tmp_path, source=source)
        else:
            result = import_charging_csv(tmp_path, source=source)

        return jsonify({
            "status":        "ok",
            "table":         table,
            "rows_imported": result["imported"],
            "rows_skipped":  result["skipped"],
            "warnings":      result.get("warnings", []),
        }), 200

    except CSVImportError as exc:
        return jsonify({"status": "error", "message": str(exc)}), 422

    except Exception as exc:
        logger.exception("Import error: %s", exc)
        return jsonify({"status": "error", "message": "Import failed.", "detail": str(exc)}), 500

    finally:
        try:
            os.unlink(tmp_path)
        except Exception:
            pass
