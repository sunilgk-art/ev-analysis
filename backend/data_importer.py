"""
data_importer.py — CSV dataset import utility for ev_adoption_db.

Provides two public functions:
  import_ev_csv(path, source)        — imports ev_registrations data
  import_charging_csv(path, source)  — imports charging_stations data

Both functions:
  1. Read the CSV with Pandas
  2. Validate required columns exist
  3. Clean: strip whitespace, fill NaN, coerce types, deduplicate
  4. Report unknown column values as warnings (don't block import)
  5. Bulk-insert using ON DUPLICATE KEY UPDATE

Can also be run as a standalone CLI script:
  python data_importer.py ev path/to/ev_data.csv
  python data_importer.py charging path/to/charging.csv
"""

import logging
import sys
import os
from typing import Any

import pandas as pd
import numpy as np

logger = logging.getLogger(__name__)


# ── Custom exception ──────────────────────────────────────────────────────────
class CSVImportError(Exception):
    """Raised when a CSV file cannot be imported (not a data-quality warning)."""


# ── Column name aliases ───────────────────────────────────────────────────────
# Maps common CSV column names from VAHAN/MoRTH exports to our schema columns.

_EV_COL_ALIASES: dict[str, str] = {
    # state
    "state_name": "state",    "State": "state",
    "State Name": "state",    "STATE": "state",
    # city
    "City": "city",           "district": "city",
    "District": "city",       "CITY": "city",
    # year
    "Year": "registration_year",    "year": "registration_year",
    "reg_year": "registration_year","YEAR": "registration_year",
    "Registration Year": "registration_year",
    # vehicle_category
    "Vehicle Category": "vehicle_category",
    "vehicle category": "vehicle_category",
    "category": "vehicle_category",
    "Category": "vehicle_category",
    "VEHICLE_CATEGORY": "vehicle_category",
    # vehicle_type
    "Fuel Type": "vehicle_type",
    "fuel_type": "vehicle_type",
    "Drive Type": "vehicle_type",
    # brand
    "Brand": "ev_brand",   "brand": "ev_brand",
    "OEM": "ev_brand",     "Maker": "ev_brand",
    "maker": "ev_brand",   "EV Brand": "ev_brand",
    # count
    "Count": "total_registrations",
    "Registrations": "total_registrations",
    "Total": "total_registrations",
    "total_ev": "total_registrations",
    "No of Vehicles": "total_registrations",
    "Number": "total_registrations",
}

_CS_COL_ALIASES: dict[str, str] = {
    "State": "state",           "state_name": "state",
    "City": "city",             "District": "city",
    "Station Name": "station_name",
    "Name": "station_name",     "station": "station_name",
    "Charger Type": "charger_type",
    "Type": "charger_type",     "charger": "charger_type",
    "Count": "station_count",   "Stations": "station_count",
    "No of Chargers": "station_count",
    "Year": "installation_year","Install Year": "installation_year",
    "Operator": "operator",     "Network": "operator",
}

# ── Valid enum values ─────────────────────────────────────────────────────────
_VALID_CATEGORIES = {"Two-Wheeler", "Three-Wheeler", "Four-Wheeler", "Bus", "Other"}
_VALID_VTYPES     = {"BEV", "PHEV", "FCEV", "Hybrid", "Unknown"}
_VALID_CHARGERS   = {
    "AC Slow (Type 2)", "DC Fast (CCS)", "DC CHAdeMO",
    "Bharat AC-001", "Bharat DC-001", "Other",
}

# ── Normalisation maps ────────────────────────────────────────────────────────
_CATEGORY_MAP = {
    "2w": "Two-Wheeler",   "2-wheeler": "Two-Wheeler",   "twowheeler": "Two-Wheeler",
    "two wheeler": "Two-Wheeler",   "bike": "Two-Wheeler",  "scooter": "Two-Wheeler",
    "motorcycle": "Two-Wheeler",
    "3w": "Three-Wheeler", "3-wheeler": "Three-Wheeler",  "threewheeler": "Three-Wheeler",
    "auto": "Three-Wheeler",  "rickshaw": "Three-Wheeler",
    "4w": "Four-Wheeler",  "4-wheeler": "Four-Wheeler",   "fourwheeler": "Four-Wheeler",
    "car": "Four-Wheeler", "suv": "Four-Wheeler",
    "bus": "Bus",          "truck": "Bus", "heavy": "Bus",
}

_VTYPE_MAP = {
    "bev": "BEV",         "battery": "BEV",   "electric": "BEV",
    "phev": "PHEV",       "plug-in": "PHEV",  "plug in hybrid": "PHEV",
    "fcev": "FCEV",       "fuel cell": "FCEV",
    "hybrid": "Hybrid",   "mild hybrid": "Hybrid",
}


# ═════════════════════════════════════════════════════════════════════════════
#  HELPERS
# ═════════════════════════════════════════════════════════════════════════════

def _apply_aliases(df: pd.DataFrame, aliases: dict[str, str]) -> pd.DataFrame:
    """Rename columns using the alias map; leaves unknown columns untouched."""
    rename = {k: v for k, v in aliases.items() if k in df.columns}
    return df.rename(columns=rename)


def _normalise_category(val: str) -> str:
    return _CATEGORY_MAP.get(val.lower().strip(), val.strip())


def _normalise_vtype(val: str) -> str:
    return _VTYPE_MAP.get(val.lower().strip(), val.strip())


def _warn_unknown(col: str, values: set, valid: set, warnings: list) -> None:
    unknowns = values - valid
    if unknowns:
        warnings.append(
            f"Column '{col}': {len(unknowns)} unrecognised value(s): "
            + ", ".join(str(v) for v in list(unknowns)[:5])
            + (" …" if len(unknowns) > 5 else "")
        )


# ═════════════════════════════════════════════════════════════════════════════
#  EV REGISTRATIONS IMPORT
# ═════════════════════════════════════════════════════════════════════════════

_EV_REQUIRED = {"state", "registration_year", "total_registrations"}
_EV_OPTIONAL_DEFAULTS = {
    "city":             "Unknown",
    "vehicle_category": "Other",
    "vehicle_type":     "Unknown",
    "ev_brand":         "Unknown",
}


def import_ev_csv(path: str, source: str = "Upload") -> dict[str, Any]:
    """
    Read, validate, clean and insert an EV registrations CSV.

    Returns:
      {"imported": int, "skipped": int, "warnings": list[str]}

    Raises ImportError for fatal issues (missing required columns, etc.)
    """
    warnings: list[str] = []

    # ── Read ──────────────────────────────────────────────────────────
    try:
        df = pd.read_csv(path, encoding="utf-8-sig", dtype=str)
    except UnicodeDecodeError:
        try:
            df = pd.read_csv(path, encoding="latin-1", dtype=str)
            warnings.append("File encoding detected as latin-1; consider saving as UTF-8.")
        except Exception as exc:
            raise CSVImportError(f"Cannot read CSV file: {exc}") from exc
    except Exception as exc:
        raise CSVImportError(f"Cannot read CSV file: {exc}") from exc

    if df.empty:
        raise CSVImportError("CSV file is empty.")

    # ── Rename columns ────────────────────────────────────────────────
    df.columns = df.columns.str.strip()
    df = _apply_aliases(df, _EV_COL_ALIASES)

    # ── Check required columns ────────────────────────────────────────
    missing = _EV_REQUIRED - set(df.columns)
    if missing:
        raise CSVImportError(
            f"Missing required column(s): {', '.join(sorted(missing))}. "
            f"Available columns: {', '.join(df.columns.tolist())}"
        )

    # ── Fill optional columns ─────────────────────────────────────────
    for col, default in _EV_OPTIONAL_DEFAULTS.items():
        if col not in df.columns:
            df[col] = default
            warnings.append(f"Column '{col}' not found — defaulted to '{default}'.")

    # ── Clean strings ─────────────────────────────────────────────────
    for col in ["state", "city", "vehicle_category", "vehicle_type", "ev_brand"]:
        if col in df.columns:
            df[col] = df[col].fillna("").astype(str).str.strip()
            df[col] = df[col].str.replace(r"\s+", " ", regex=True)

    # ── Normalise enums ───────────────────────────────────────────────
    df["vehicle_category"] = df["vehicle_category"].apply(_normalise_category)
    df["vehicle_type"]     = df["vehicle_type"].apply(_normalise_vtype)

    # Warn on unknown enum values (don't drop — we still import as-is)
    _warn_unknown("vehicle_category", set(df["vehicle_category"].unique()), _VALID_CATEGORIES, warnings)
    _warn_unknown("vehicle_type",     set(df["vehicle_type"].unique()),     _VALID_VTYPES,     warnings)

    # ── Coerce numerics ───────────────────────────────────────────────
    df["registration_year"]   = pd.to_numeric(df["registration_year"],   errors="coerce")
    df["total_registrations"] = pd.to_numeric(df["total_registrations"], errors="coerce")

    before = len(df)
    df = df.dropna(subset=["state", "registration_year", "total_registrations"])
    df = df[df["state"] != ""]
    df = df[df["registration_year"] > 0]
    df = df[df["total_registrations"] >= 0]
    skipped_null = before - len(df)
    if skipped_null:
        warnings.append(f"{skipped_null} rows dropped: missing state, year, or count.")

    df["registration_year"]   = df["registration_year"].astype(int)
    df["total_registrations"] = df["total_registrations"].astype(int)

    # ── De-duplicate within the file ──────────────────────────────────
    dup_cols = ["state", "city", "registration_year", "vehicle_category", "vehicle_type", "ev_brand"]
    before_dedup = len(df)
    df = df.groupby(dup_cols, as_index=False)["total_registrations"].sum()
    skipped_dup = before_dedup - len(df)
    if skipped_dup:
        warnings.append(f"{skipped_dup} duplicate rows within CSV were aggregated.")

    if df.empty:
        raise CSVImportError("No valid rows remain after cleaning. Check data format.")

    # ── Insert into database ──────────────────────────────────────────
    from database import get_connection
    from mysql.connector import Error as MySQLError

    inserted = 0
    skipped  = 0

    sql = (
        "INSERT INTO ev_registrations "
        "(state_id, brand_id, state, city, registration_year, "
        " vehicle_category, vehicle_type, ev_brand, total_registrations, "
        " data_source, is_verified) "
        "VALUES ("
        "  (SELECT id FROM states    WHERE state_name = %s LIMIT 1),"
        "  (SELECT id FROM ev_brands WHERE brand_name = %s LIMIT 1),"
        "  %s, %s, %s, %s, %s, %s, %s, %s, 0"
        ") "
        "ON DUPLICATE KEY UPDATE "
        "  total_registrations = VALUES(total_registrations),"
        "  data_source         = VALUES(data_source),"
        "  updated_at          = CURRENT_TIMESTAMP"
    )

    try:
        with get_connection() as conn:
            cursor = conn.cursor()
            for _, row in df.iterrows():
                try:
                    cursor.execute(sql, (
                        row["state"],           # state_id lookup
                        row["ev_brand"],        # brand_id lookup
                        row["state"],
                        row["city"],
                        int(row["registration_year"]),
                        row["vehicle_category"],
                        row["vehicle_type"],
                        row["ev_brand"],
                        int(row["total_registrations"]),
                        source,
                    ))
                    inserted += 1
                except MySQLError as exc:
                    skipped += 1
                    logger.debug("Row skipped: %s", exc)
            cursor.close()
    except Exception as exc:
        raise CSVImportError(f"Database insert failed: {exc}") from exc

    logger.info(
        "EV import complete: %d inserted/updated, %d skipped, source=%s",
        inserted, skipped, source,
    )
    return {"imported": inserted, "skipped": skipped, "warnings": warnings}


# ═════════════════════════════════════════════════════════════════════════════
#  CHARGING STATIONS IMPORT
# ═════════════════════════════════════════════════════════════════════════════

_CS_REQUIRED = {"state", "installation_year", "station_count"}
_CS_OPTIONAL_DEFAULTS = {
    "city":         "Unknown",
    "station_name": "Unknown",
    "charger_type": "Other",
    "operator":     "Unknown",
}


def import_charging_csv(path: str, source: str = "Upload") -> dict[str, Any]:
    """
    Read, validate, clean and insert a charging stations CSV.

    Returns:
      {"imported": int, "skipped": int, "warnings": list[str]}

    Raises ImportError for fatal issues.
    """
    warnings: list[str] = []

    try:
        df = pd.read_csv(path, encoding="utf-8-sig", dtype=str)
    except UnicodeDecodeError:
        df = pd.read_csv(path, encoding="latin-1", dtype=str)
        warnings.append("File encoding detected as latin-1.")
    except Exception as exc:
        raise CSVImportError(f"Cannot read CSV file: {exc}") from exc

    if df.empty:
        raise CSVImportError("CSV file is empty.")

    df.columns = df.columns.str.strip()
    df = _apply_aliases(df, _CS_COL_ALIASES)

    missing = _CS_REQUIRED - set(df.columns)
    if missing:
        raise CSVImportError(
            f"Missing required column(s): {', '.join(sorted(missing))}. "
            f"Available: {', '.join(df.columns.tolist())}"
        )

    for col, default in _CS_OPTIONAL_DEFAULTS.items():
        if col not in df.columns:
            df[col] = default
            warnings.append(f"Column '{col}' not found — defaulted to '{default}'.")

    for col in ["state", "city", "station_name", "charger_type", "operator"]:
        if col in df.columns:
            df[col] = df[col].fillna("").astype(str).str.strip()

    # Normalise charger_type to known enum values (best-effort)
    charger_norm = {
        "ac slow": "AC Slow (Type 2)", "type 2": "AC Slow (Type 2)", "ac": "AC Slow (Type 2)",
        "dc fast": "DC Fast (CCS)", "ccs": "DC Fast (CCS)", "dc ccs": "DC Fast (CCS)",
        "chademo": "DC CHAdeMO", "dc chademo": "DC CHAdeMO",
        "bharat ac": "Bharat AC-001", "bharat ac001": "Bharat AC-001",
        "bharat dc": "Bharat DC-001", "bharat dc001": "Bharat DC-001",
    }
    df["charger_type"] = df["charger_type"].apply(
        lambda v: charger_norm.get(v.lower().strip(), v.strip())
    )
    _warn_unknown("charger_type", set(df["charger_type"].unique()), _VALID_CHARGERS, warnings)

    df["installation_year"] = pd.to_numeric(df["installation_year"], errors="coerce")
    df["station_count"]     = pd.to_numeric(df["station_count"],     errors="coerce")

    before = len(df)
    df = df.dropna(subset=["state", "installation_year", "station_count"])
    df = df[df["state"] != ""]
    df = df[df["station_count"] > 0]
    skipped_null = before - len(df)
    if skipped_null:
        warnings.append(f"{skipped_null} rows dropped: missing state, year, or count.")

    df["installation_year"] = df["installation_year"].astype(int)
    df["station_count"]     = df["station_count"].astype(int)

    # De-duplicate within file
    dup_cols = ["state", "city", "station_name", "charger_type", "installation_year"]
    before_dedup = len(df)
    df = df.groupby(dup_cols, as_index=False)["station_count"].sum()
    if before_dedup - len(df):
        warnings.append(f"{before_dedup - len(df)} duplicate rows within CSV were aggregated.")

    if df.empty:
        raise CSVImportError("No valid rows remain after cleaning.")

    from database import get_connection
    from mysql.connector import Error as MySQLError

    inserted = 0
    skipped  = 0

    sql = (
        "INSERT INTO charging_stations "
        "(state_id, state, city, station_name, charger_type, "
        " station_count, installation_year, operator, data_source, is_verified) "
        "VALUES ("
        "  (SELECT id FROM states WHERE state_name = %s LIMIT 1),"
        "  %s, %s, %s, %s, %s, %s, %s, %s, 0"
        ") "
        "ON DUPLICATE KEY UPDATE "
        "  station_count = VALUES(station_count),"
        "  operator      = VALUES(operator),"
        "  data_source   = VALUES(data_source),"
        "  updated_at    = CURRENT_TIMESTAMP"
    )

    try:
        with get_connection() as conn:
            cursor = conn.cursor()
            for _, row in df.iterrows():
                try:
                    cursor.execute(sql, (
                        row["state"],           # state_id lookup
                        row["state"],
                        row["city"],
                        row["station_name"],
                        row["charger_type"],
                        int(row["station_count"]),
                        int(row["installation_year"]),
                        row["operator"],
                        source,
                    ))
                    inserted += 1
                except MySQLError as exc:
                    skipped += 1
                    logger.debug("Row skipped: %s", exc)
            cursor.close()
    except Exception as exc:
        raise CSVImportError(f"Database insert failed: {exc}") from exc

    logger.info(
        "Charging import complete: %d inserted/updated, %d skipped, source=%s",
        inserted, skipped, source,
    )
    return {"imported": inserted, "skipped": skipped, "warnings": warnings}


# ═════════════════════════════════════════════════════════════════════════════
#  CLI ENTRY POINT
# ═════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s [%(levelname)s] %(message)s",
    )

    if len(sys.argv) < 3:
        print("Usage:  python data_importer.py <table> <csv_path> [source_label]")
        print("  table: ev | charging")
        print("  csv_path: path to CSV file")
        print("  source_label: optional (default 'CLI')")
        sys.exit(1)

    table_arg  = sys.argv[1].lower()
    csv_path   = sys.argv[2]
    src_label  = sys.argv[3] if len(sys.argv) > 3 else "CLI"

    if not os.path.isfile(csv_path):
        print(f"[ERR] File not found: {csv_path}")
        sys.exit(1)

    try:
        if table_arg == "ev":
            result = import_ev_csv(csv_path, source=src_label)
            print(f"[OK] EV registrations imported: {result['imported']} rows")
        elif table_arg == "charging":
            result = import_charging_csv(csv_path, source=src_label)
            print(f"[OK] Charging stations imported: {result['imported']} rows")
        else:
            print(f"[ERR] Unknown table '{table_arg}'. Use 'ev' or 'charging'.")
            sys.exit(1)

        if result.get("skipped"):
            print(f"     Skipped: {result['skipped']} rows")
        for w in result.get("warnings", []):
            print(f"  [WARN] {w}")

    except CSVImportError as e:
        print(f"[ERR] Import failed: {e}")
        sys.exit(1)
