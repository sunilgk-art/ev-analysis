"""
models.py — Pandas-powered data processing layer.
Queries the ev_adoption_db schema (01_schema.sql).

Column mapping (ev_adoption_db  →  API response keys):
  ev_registrations.state              → state
  ev_registrations.city               → city
  ev_registrations.registration_year  → year
  ev_registrations.vehicle_category   → vehicle_category   (Two-Wheeler / Three-Wheeler / Four-Wheeler / Bus)
  ev_registrations.vehicle_type       → vehicle_type        (BEV / PHEV / FCEV / Hybrid)
  ev_registrations.ev_brand           → ev_brand
  ev_registrations.total_registrations→ total_registrations

API response normalisation (kept consistent with the original Flask routes):
  total_ev      = SUM(total_registrations)
  two_wheeler   = SUM where vehicle_category = 'Two-Wheeler'
  three_wheeler = SUM where vehicle_category = 'Three-Wheeler'
  four_wheeler  = SUM where vehicle_category = 'Four-Wheeler'
  bus_heavy     = SUM where vehicle_category = 'Bus'
"""

import logging
import numpy as np
import pandas as pd

from database import query_to_df

logger = logging.getLogger(__name__)


# ═══════════════════════════════════════════════════════════════════════
#  HELPERS
# ═══════════════════════════════════════════════════════════════════════

def _clean_ev_df(df: pd.DataFrame) -> pd.DataFrame:
    """
    Standard cleaning pipeline for DataFrames from ev_registrations.

    Steps:
      1. Drop exact duplicate rows
      2. Coerce numeric columns; fill NaN → 0
      3. Strip whitespace from string columns
      4. Remove rows with blank state or zero/null year
    """
    if df.empty:
        return df

    before = len(df)
    df = df.drop_duplicates()
    removed = before - len(df)
    if removed:
        logger.debug("Removed %d duplicate rows", removed)

    int_cols = ["total_registrations", "registration_year"]
    for col in int_cols:
        if col in df.columns:
            df[col] = pd.to_numeric(df[col], errors="coerce").fillna(0).astype(int)

    str_cols = ["state", "city", "vehicle_category", "vehicle_type", "ev_brand"]
    for col in str_cols:
        if col in df.columns:
            df[col] = df[col].fillna("").astype(str).str.strip()

    if "state" in df.columns:
        df = df[df["state"] != ""]
    if "registration_year" in df.columns:
        df = df[df["registration_year"] > 0]

    return df.reset_index(drop=True)


def _category_sums(df: pd.DataFrame) -> dict:
    """Return per-category sums as a normalised dict."""
    return {
        "two_wheeler":   int(df.loc[df["vehicle_category"] == "Two-Wheeler",   "total_registrations"].sum()),
        "three_wheeler": int(df.loc[df["vehicle_category"] == "Three-Wheeler", "total_registrations"].sum()),
        "four_wheeler":  int(df.loc[df["vehicle_category"] == "Four-Wheeler",  "total_registrations"].sum()),
        "bus_heavy":     int(df.loc[df["vehicle_category"] == "Bus",           "total_registrations"].sum()),
    }


def _safe_pct_change(series: pd.Series) -> pd.Series:
    pct = series.pct_change() * 100
    return pct.replace([np.inf, -np.inf], 0).fillna(0).round(2)


def _to_python(obj):
    """Recursively convert numpy scalars to native Python types."""
    if isinstance(obj, dict):
        return {k: _to_python(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_to_python(i) for i in obj]
    if isinstance(obj, (np.integer,)):
        return int(obj)
    if isinstance(obj, (np.floating,)):
        return round(float(obj), 4)
    if isinstance(obj, (np.bool_,)):
        return bool(obj)
    if isinstance(obj, pd.Timestamp):
        return obj.isoformat()
    return obj


# ═══════════════════════════════════════════════════════════════════════
#  1. SUMMARY  →  GET /api/summary
# ═══════════════════════════════════════════════════════════════════════

def get_summary() -> dict:
    """
    Returns aggregated KPI statistics from ev_adoption_db.
    Maps ev_registrations columns to the standard API response shape.
    """
    ev_df = query_to_df(
        "SELECT state, registration_year, vehicle_category, total_registrations "
        "FROM ev_registrations"
    )
    ev_df = _clean_ev_df(ev_df)

    if ev_df.empty:
        return {
            "total_registrations": 0, "total_states": 0,
            "total_stations": 0, "top_category": "N/A",
            "registration_delta": "N/A", "station_delta": "N/A",
        }

    total_registrations = int(ev_df["total_registrations"].sum())
    total_states        = int(ev_df["state"].nunique())

    cat_sums = _category_sums(ev_df)
    # Map internal names to display names
    display_cat = {
        "two_wheeler":   "2-Wheeler",
        "three_wheeler": "3-Wheeler",
        "four_wheeler":  "4-Wheeler",
        "bus_heavy":     "Bus / Heavy",
    }
    top_key  = max(cat_sums, key=cat_sums.get)
    top_pct  = round(cat_sums[top_key] / total_registrations * 100, 1) if total_registrations else 0
    top_cat  = f"{display_cat[top_key]} ({top_pct}%)"

    # YoY delta
    yearly = ev_df.groupby("registration_year")["total_registrations"].sum().sort_index()
    if len(yearly) >= 2:
        prev, latest = int(yearly.iloc[-2]), int(yearly.iloc[-1])
        delta_pct = round((latest - prev) / prev * 100, 1) if prev else 0
        sign = "+" if delta_pct >= 0 else ""
        delta_str = f"{sign}{delta_pct}% vs {int(yearly.index[-2])}"
    else:
        delta_str = "N/A"

    # Charging stations
    cs_df = query_to_df("SELECT SUM(station_count) AS total FROM charging_stations")
    total_stations = int(cs_df["total"].iloc[0]) if not cs_df.empty else 0

    cs_delta_df = query_to_df(
        "SELECT installation_year AS yr, SUM(station_count) AS cnt "
        "FROM charging_stations GROUP BY installation_year ORDER BY installation_year"
    )
    if not cs_delta_df.empty and len(cs_delta_df) >= 2:
        s_prev   = int(cs_delta_df["cnt"].iloc[-2])
        s_latest = int(cs_delta_df["cnt"].iloc[-1])
        s_pct    = round((s_latest - s_prev) / s_prev * 100, 1) if s_prev else 0
        sign     = "+" if s_pct >= 0 else ""
        station_delta = f"{sign}{s_pct}% vs {int(cs_delta_df['yr'].iloc[-2])}"
    else:
        station_delta = "N/A"

    return _to_python({
        "total_registrations":  total_registrations,
        "total_states":         total_states,
        "total_stations":       total_stations,
        "top_category":         top_cat,
        "registration_delta":   delta_str,
        "station_delta":        station_delta,
        "category_breakdown": {
            "2-Wheeler":   cat_sums["two_wheeler"],
            "3-Wheeler":   cat_sums["three_wheeler"],
            "4-Wheeler":   cat_sums["four_wheeler"],
            "Bus / Heavy": cat_sums["bus_heavy"],
        },
    })


# ═══════════════════════════════════════════════════════════════════════
#  2. STATES LIST  →  GET /api/states
# ═══════════════════════════════════════════════════════════════════════

def get_states() -> list[str]:
    df = query_to_df(
        "SELECT DISTINCT state FROM ev_registrations ORDER BY state"
    )
    if df.empty:
        return []
    return df["state"].str.strip().tolist()


# ═══════════════════════════════════════════════════════════════════════
#  3. YEARS LIST  →  GET /api/years
# ═══════════════════════════════════════════════════════════════════════

def get_years() -> list[int]:
    df = query_to_df(
        "SELECT DISTINCT registration_year FROM ev_registrations "
        "ORDER BY registration_year ASC"
    )
    if df.empty:
        return []
    return [int(y) for y in df["registration_year"].tolist()]


# ═══════════════════════════════════════════════════════════════════════
#  4. EV GROWTH (year-wise)  →  GET /api/ev-growth
# ═══════════════════════════════════════════════════════════════════════

def get_ev_growth() -> list[dict]:
    df = query_to_df(
        "SELECT registration_year, SUM(total_registrations) AS total_ev "
        "FROM ev_registrations GROUP BY registration_year ORDER BY registration_year ASC"
    )
    df = _clean_ev_df(df.rename(columns={"registration_year": "year"}))
    if df.empty:
        return []

    df = df.sort_values("year")
    df["yoy_pct"] = _safe_pct_change(df["total_ev"])

    return [
        {
            "year":     int(row["year"]),
            "total_ev": int(row["total_ev"]),
            "yoy_pct":  float(round(row["yoy_pct"], 2)),
        }
        for _, row in df.iterrows()
    ]


# ═══════════════════════════════════════════════════════════════════════
#  5. STATE ANALYSIS  →  GET /api/state-analysis
# ═══════════════════════════════════════════════════════════════════════

def get_state_analysis(
    state: str | None = None,
    year: int | None = None,
    vehicle_type: str | None = None,
) -> list[dict]:
    """
    Returns per-state EV totals (optionally filtered).
    vehicle_type uses the short codes: 2W / 3W / 4W / bus
    which map to vehicle_category values in ev_adoption_db.
    """
    sql = (
        "SELECT state, registration_year, vehicle_category, "
        "total_registrations FROM ev_registrations WHERE 1=1"
    )
    params: list = []

    if state:
        sql += " AND state = %s";       params.append(state)
    if year:
        sql += " AND registration_year = %s"; params.append(int(year))

    # Short-code → vehicle_category mapping
    vt_cat_map = {
        "2W":  "Two-Wheeler",
        "3W":  "Three-Wheeler",
        "4W":  "Four-Wheeler",
        "bus": "Bus",
    }
    if vehicle_type and vehicle_type in vt_cat_map:
        sql += " AND vehicle_category = %s"
        params.append(vt_cat_map[vehicle_type])

    df = query_to_df(sql, tuple(params) if params else None)
    df = _clean_ev_df(df)

    if df.empty:
        return []

    # Pivot categories to columns
    agg = df.groupby("state").agg(
        total_ev                  = ("total_registrations", "sum"),
    ).reset_index()

    cat_pivot = (
        df.groupby(["state", "vehicle_category"])["total_registrations"]
        .sum()
        .unstack(fill_value=0)
        .rename(columns={
            "Two-Wheeler":   "two_wheeler",
            "Three-Wheeler": "three_wheeler",
            "Four-Wheeler":  "four_wheeler",
            "Bus":           "bus_heavy",
        })
        .reset_index()
    )
    # Ensure all category columns exist
    for col in ["two_wheeler", "three_wheeler", "four_wheeler", "bus_heavy"]:
        if col not in cat_pivot.columns:
            cat_pivot[col] = 0

    agg = agg.merge(cat_pivot, on="state", how="left").fillna(0)
    agg = agg.sort_values("total_ev", ascending=False)

    # Charging stations
    cs_df = query_to_df(
        "SELECT state, SUM(station_count) AS charging_stations "
        "FROM charging_stations GROUP BY state"
    )
    if not cs_df.empty:
        cs_df["state"] = cs_df["state"].str.strip()
        agg = agg.merge(cs_df, on="state", how="left")
        agg["charging_stations"] = agg["charging_stations"].fillna(0).astype(int)
    else:
        agg["charging_stations"] = 0

    # YoY growth (latest two years per state)
    if not year:
        yoy_df = (
            df.groupby(["state", "registration_year"])["total_registrations"]
            .sum().reset_index()
            .sort_values(["state", "registration_year"])
        )
        def _state_yoy(g):
            if len(g) >= 2:
                prev = g.iloc[-2]["total_registrations"]
                last = g.iloc[-1]["total_registrations"]
                return round((last - prev) / prev * 100, 1) if prev else 0.0
            return 0.0
        yoy_map = yoy_df.groupby("state").apply(_state_yoy).to_dict()
        agg["yoy_growth"] = agg["state"].map(yoy_map).fillna(0).round(1)
    else:
        agg["yoy_growth"] = 0.0

    result = []
    for _, row in agg.iterrows():
        result.append(_to_python({
            "state":             row["state"],
            "total_ev":          int(row["total_ev"]),
            "two_wheeler":       int(row.get("two_wheeler", 0)),
            "three_wheeler":     int(row.get("three_wheeler", 0)),
            "four_wheeler":      int(row.get("four_wheeler", 0)),
            "bus_heavy":         int(row.get("bus_heavy", 0)),
            "charging_stations": int(row["charging_stations"]),
            "yoy_growth":        float(row["yoy_growth"]),
        }))
    return result


# ═══════════════════════════════════════════════════════════════════════
#  6. VEHICLE TYPES  →  GET /api/vehicle-types
# ═══════════════════════════════════════════════════════════════════════

def get_vehicle_types(
    state: str | None = None,
    year: int | None = None,
) -> list[dict]:
    sql = (
        "SELECT vehicle_category, SUM(total_registrations) AS cnt "
        "FROM ev_registrations WHERE 1=1"
    )
    params: list = []
    if state:
        sql += " AND state = %s";             params.append(state)
    if year:
        sql += " AND registration_year = %s"; params.append(int(year))
    sql += " GROUP BY vehicle_category ORDER BY cnt DESC"

    df = query_to_df(sql, tuple(params) if params else None)
    if df.empty:
        return []

    df["cnt"] = df["cnt"].fillna(0).astype(int)
    total = int(df["cnt"].sum()) or 1

    # Normalise category names for the API
    cat_display = {
        "Two-Wheeler":   "2-Wheeler",
        "Three-Wheeler": "3-Wheeler",
        "Four-Wheeler":  "4-Wheeler",
        "Bus":           "Bus / Heavy",
    }
    return [
        {
            "type":       cat_display.get(row["vehicle_category"], row["vehicle_category"]),
            "count":      int(row["cnt"]),
            "percentage": round(int(row["cnt"]) / total * 100, 2),
        }
        for _, row in df.iterrows()
    ]


# ═══════════════════════════════════════════════════════════════════════
#  7. CHARGING STATIONS  →  GET /api/charging-stations
# ═══════════════════════════════════════════════════════════════════════

def get_charging_stations(state: str | None = None) -> dict:
    sql_state = (
        "SELECT state, SUM(station_count) AS count "
        "FROM charging_stations"
    )
    params: list = []
    if state:
        sql_state += " WHERE state = %s"; params.append(state)
    sql_state += " GROUP BY state ORDER BY count DESC"

    df_state = query_to_df(sql_state, tuple(params) if params else None)
    if not df_state.empty:
        df_state["state"] = df_state["state"].str.strip()
        df_state["count"] = df_state["count"].fillna(0).astype(int)

    df_type = query_to_df(
        "SELECT charger_type AS type, SUM(station_count) AS count "
        "FROM charging_stations GROUP BY charger_type ORDER BY count DESC"
    )
    if not df_type.empty:
        df_type["count"] = df_type["count"].fillna(0).astype(int)

    total = int(df_state["count"].sum()) if not df_state.empty else 0

    return _to_python({
        "by_state": df_state.head(10).to_dict(orient="records") if not df_state.empty else [],
        "by_type":  df_type.to_dict(orient="records")          if not df_type.empty  else [],
        "total":    total,
    })


# ═══════════════════════════════════════════════════════════════════════
#  8. TOP STATES  →  GET /api/top-states
# ═══════════════════════════════════════════════════════════════════════

def get_top_states(limit: int = 10) -> list[dict]:
    df = query_to_df(
        "SELECT state, registration_year, total_registrations FROM ev_registrations"
    )
    df = _clean_ev_df(df)
    if df.empty:
        return []

    state_totals = (
        df.groupby("state")["total_registrations"]
        .sum().reset_index()
        .rename(columns={"total_registrations": "total_ev"})
        .sort_values("total_ev", ascending=False)
        .head(limit)
    )
    grand_total = int(state_totals["total_ev"].sum()) or 1

    # YoY
    yoy_df = (
        df[df["state"].isin(state_totals["state"])]
        .groupby(["state", "registration_year"])["total_registrations"]
        .sum().reset_index().sort_values(["state", "registration_year"])
    )
    def _yoy(g):
        if len(g) >= 2:
            prev = g.iloc[-2]["total_registrations"]
            last = g.iloc[-1]["total_registrations"]
            return round((last - prev) / prev * 100, 1) if prev else 0.0
        return 0.0
    yoy_map = yoy_df.groupby("state").apply(_yoy).to_dict()

    result = []
    for rank, (_, row) in enumerate(state_totals.iterrows(), start=1):
        result.append(_to_python({
            "rank":       rank,
            "state":      row["state"],
            "total_ev":   int(row["total_ev"]),
            "share_pct":  round(row["total_ev"] / grand_total * 100, 2),
            "yoy_growth": yoy_map.get(row["state"], 0.0),
        }))
    return result


# ═══════════════════════════════════════════════════════════════════════
#  9. FILTER  →  GET /api/filter
# ═══════════════════════════════════════════════════════════════════════

def get_filtered_data(
    state: str | None = None,
    year: int | None = None,
    vehicle_type: str | None = None,
) -> list[dict]:
    sql = (
        "SELECT state, city, registration_year, vehicle_category, "
        "vehicle_type, ev_brand, total_registrations "
        "FROM ev_registrations WHERE 1=1"
    )
    params: list = []

    if state:
        sql += " AND state = %s";             params.append(state)
    if year:
        sql += " AND registration_year = %s"; params.append(int(year))

    vt_cat_map = {"2W": "Two-Wheeler", "3W": "Three-Wheeler",
                  "4W": "Four-Wheeler", "bus": "Bus"}
    if vehicle_type and vehicle_type in vt_cat_map:
        sql += " AND vehicle_category = %s"
        params.append(vt_cat_map[vehicle_type])

    sql += " ORDER BY registration_year ASC, total_registrations DESC"

    df = query_to_df(sql, tuple(params) if params else None)
    df = _clean_ev_df(df)
    if df.empty:
        return []

    result = []
    for _, row in df.iterrows():
        result.append(_to_python({
            "state":               row["state"],
            "city":                row["city"],
            "year":                int(row["registration_year"]),
            "vehicle_category":    row["vehicle_category"],
            "vehicle_type":        row["vehicle_type"],
            "ev_brand":            row["ev_brand"],
            "total_registrations": int(row["total_registrations"]),
        }))
    return result


# ═══════════════════════════════════════════════════════════════════════
#  10. BRAND ANALYSIS  →  GET /api/brand-analysis
# ═══════════════════════════════════════════════════════════════════════

def get_brand_analysis(
    category: str | None = None,
    state: str | None = None,
    year: int | None = None,
    limit: int = 15,
) -> list[dict]:
    """
    Returns EV brand rankings with market share and state presence.
    """
    sql = (
        "SELECT ev_brand, vehicle_category, state, registration_year, "
        "SUM(total_registrations) AS cnt "
        "FROM ev_registrations WHERE ev_brand != '' AND ev_brand != 'Unknown'"
    )
    params: list = []

    if category:
        sql += " AND vehicle_category = %s"; params.append(category)
    if state:
        sql += " AND state = %s";            params.append(state)
    if year:
        sql += " AND registration_year = %s"; params.append(int(year))

    sql += " GROUP BY ev_brand, vehicle_category, state, registration_year"

    df = query_to_df(sql, tuple(params) if params else None)
    if df.empty:
        return []

    df["cnt"] = pd.to_numeric(df["cnt"], errors="coerce").fillna(0).astype(int)

    # Aggregate by brand + category
    brand_agg = (
        df.groupby(["ev_brand", "vehicle_category"])
        .agg(
            total_ev      = ("cnt", "sum"),
            states_present= ("state", "nunique"),
        )
        .reset_index()
        .sort_values("total_ev", ascending=False)
        .head(limit)
    )

    grand_total = int(brand_agg["total_ev"].sum()) or 1

    # YoY per brand
    yoy_df = (
        df.groupby(["ev_brand", "registration_year"])["cnt"]
        .sum().reset_index()
        .sort_values(["ev_brand", "registration_year"])
    )
    def _brand_yoy(g):
        if len(g) >= 2:
            prev = g.iloc[-2]["cnt"]
            last = g.iloc[-1]["cnt"]
            return round((last - prev) / prev * 100, 1) if prev else 0.0
        return 0.0
    yoy_map = yoy_df.groupby("ev_brand").apply(_brand_yoy).to_dict()

    result = []
    for _, row in brand_agg.iterrows():
        result.append(_to_python({
            "brand":          row["ev_brand"],
            "category":       row["vehicle_category"],
            "total_ev":       int(row["total_ev"]),
            "market_share":   round(int(row["total_ev"]) / grand_total * 100, 2),
            "states_present": int(row["states_present"]),
            "yoy_growth":     yoy_map.get(row["ev_brand"], 0.0),
        }))
    return result


# ═══════════════════════════════════════════════════════════════════════
#  11. PREDICTION  →  GET /api/prediction
#  Linear regression on historical year-wise totals using numpy.
# ═══════════════════════════════════════════════════════════════════════

def get_ev_prediction(
    horizon: int = 3,
    state: str | None = None,
    category: str | None = None,
) -> dict:
    """
    Projects future EV registrations using linear regression
    fitted on historical annual totals.

    Returns historical data + projected years with 95% confidence band.
    """
    sql = (
        "SELECT registration_year, SUM(total_registrations) AS total "
        "FROM ev_registrations WHERE 1=1"
    )
    params: list = []
    if state:
        sql += " AND state = %s";             params.append(state)
    if category:
        sql += " AND vehicle_category = %s";  params.append(category)
    sql += " GROUP BY registration_year ORDER BY registration_year"

    df = query_to_df(sql, tuple(params) if params else None)
    if df.empty or len(df) < 2:
        return {"historical": [], "projected": [], "r_squared": 0}

    df["registration_year"] = pd.to_numeric(df["registration_year"], errors="coerce")
    df["total"]             = pd.to_numeric(df["total"], errors="coerce").fillna(0)
    df = df.dropna().sort_values("registration_year")

    years  = df["registration_year"].values.astype(float)
    totals = df["total"].values.astype(float)

    # Fit: y = m*x + b
    n     = len(years)
    x_bar = years.mean()
    y_bar = totals.mean()
    m     = float(np.sum((years - x_bar) * (totals - y_bar)) / np.sum((years - x_bar) ** 2))
    b     = float(y_bar - m * x_bar)

    # R² score
    y_pred_hist = m * years + b
    ss_res = float(np.sum((totals - y_pred_hist) ** 2))
    ss_tot = float(np.sum((totals - y_bar) ** 2))
    r2     = round(1 - ss_res / ss_tot if ss_tot else 0, 4)

    # Standard error for confidence band
    se = float(np.sqrt(ss_res / max(n - 2, 1)))
    t_95 = 1.96  # approximate 95% z-value

    historical = [
        {
            "year":      int(y),
            "actual":    int(t),
            "fitted":    max(0, int(m * y + b)),
        }
        for y, t in zip(years, totals)
    ]

    latest_year = int(years[-1])
    projected = []
    for i in range(1, horizon + 1):
        proj_year = latest_year + i
        proj_val  = max(0, int(m * proj_year + b))
        margin    = int(t_95 * se * (1 + (proj_year - x_bar) ** 2 / np.sum((years - x_bar) ** 2)) ** 0.5)
        projected.append({
            "year":       proj_year,
            "projected":  proj_val,
            "lower_bound": max(0, proj_val - margin),
            "upper_bound": proj_val + margin,
        })

    return _to_python({
        "historical": historical,
        "projected":  projected,
        "r_squared":  r2,
        "trend_slope": round(m, 2),
        "model":      "linear_regression",
    })


# ═══════════════════════════════════════════════════════════════════════
#  12. INSIGHTS  →  GET /api/insights
# ═══════════════════════════════════════════════════════════════════════

def get_insights() -> list[dict]:
    """
    Derives auto-generated text insights from the latest data.
    Returns a list of insight objects: {type, title, description, value}.
    """
    insights: list[dict] = []

    try:
        # ── Insight 1: Fastest-growing state ───────────────────
        df = query_to_df(
            "SELECT state, registration_year, SUM(total_registrations) AS t "
            "FROM ev_registrations GROUP BY state, registration_year ORDER BY state, registration_year"
        )
        if not df.empty:
            df["t"] = pd.to_numeric(df["t"], errors="coerce").fillna(0)
            df["registration_year"] = pd.to_numeric(df["registration_year"], errors="coerce")
            df = df.dropna()
            years_sorted = sorted(df["registration_year"].unique())
            if len(years_sorted) >= 2:
                ly, py = years_sorted[-1], years_sorted[-2]
                latest = df[df["registration_year"] == ly].set_index("state")["t"]
                prev   = df[df["registration_year"] == py].set_index("state")["t"]
                common = latest.index.intersection(prev.index)
                growth = ((latest[common] - prev[common]) / prev[common].replace(0, np.nan) * 100).dropna()
                if not growth.empty:
                    top_state = growth.idxmax()
                    top_pct   = round(float(growth.max()), 1)
                    insights.append({
                        "type": "fastest_growth",
                        "icon": "fa-rocket",
                        "title": "Fastest Growing State",
                        "description": f"{top_state} recorded the highest YoY growth in EV registrations.",
                        "value": f"+{top_pct}%",
                        "state": top_state,
                    })

        # ── Insight 2: Top brand nationally ────────────────────
        df_brand = query_to_df(
            "SELECT ev_brand, SUM(total_registrations) AS t "
            "FROM ev_registrations WHERE ev_brand != '' AND ev_brand != 'Unknown' "
            "GROUP BY ev_brand ORDER BY t DESC LIMIT 1"
        )
        if not df_brand.empty:
            brand = df_brand.iloc[0]["ev_brand"]
            count = int(df_brand.iloc[0]["t"])
            insights.append({
                "type":  "top_brand",
                "icon":  "fa-trophy",
                "title": "Top EV Brand Nationally",
                "description": f"{brand} leads with the most registrations across all states.",
                "value": EVUtils_format(count),
                "brand": brand,
            })

        # ── Insight 3: Charging gap ─────────────────────────────
        ev_state_df = query_to_df(
            "SELECT state, SUM(total_registrations) AS ev_count "
            "FROM ev_registrations GROUP BY state"
        )
        cs_state_df = query_to_df(
            "SELECT state, SUM(station_count) AS cs_count "
            "FROM charging_stations GROUP BY state"
        )
        if not ev_state_df.empty and not cs_state_df.empty:
            merged = ev_state_df.merge(cs_state_df, on="state", how="left").fillna(0)
            merged["ev_count"] = pd.to_numeric(merged["ev_count"], errors="coerce").fillna(0)
            merged["cs_count"] = pd.to_numeric(merged["cs_count"], errors="coerce").fillna(0)
            merged["ev_per_charger"] = merged["ev_count"] / merged["cs_count"].replace(0, np.nan)
            # Guard: idxmax() raises ValueError on an all-NaN series
            valid_rows = merged["ev_per_charger"].dropna()
            if not valid_rows.empty:
                gap_idx   = merged["ev_per_charger"].idxmax()
                gap_state = merged.loc[gap_idx, "state"]
                gap_ratio = round(float(merged.loc[gap_idx, "ev_per_charger"]), 0)
                insights.append({
                    "type":  "charging_gap",
                    "icon":  "fa-charging-station",
                    "title": "Largest Charging Infrastructure Gap",
                    "description": f"{gap_state} has the highest EV-to-charger ratio, indicating urgent infrastructure need.",
                    "value": f"{int(gap_ratio)} EVs/charger",
                    "state": gap_state,
                })

        # ── Insight 4: Overall YoY headline ────────────────────
        yr_df = query_to_df(
            "SELECT registration_year, SUM(total_registrations) AS t "
            "FROM ev_registrations GROUP BY registration_year ORDER BY registration_year DESC LIMIT 2"
        )
        if not yr_df.empty and len(yr_df) >= 2:
            yr_df["t"] = pd.to_numeric(yr_df["t"], errors="coerce").fillna(0)
            latest_total = int(yr_df.iloc[0]["t"])
            prev_total   = int(yr_df.iloc[1]["t"])
            latest_year  = int(yr_df.iloc[0]["registration_year"])
            if prev_total:
                yoy = round((latest_total - prev_total) / prev_total * 100, 1)
                sign = "+" if yoy >= 0 else ""
                insights.append({
                    "type":  "overall_growth",
                    "icon":  "fa-chart-line",
                    "title": f"{latest_year} EV Growth",
                    "description": f"India's EV registrations grew {sign}{yoy}% in {latest_year} compared to the previous year.",
                    "value": f"{sign}{yoy}%",
                })

        # ── Insight 5: Top two-wheeler state ───────────────────
        tw_df = query_to_df(
            "SELECT state, SUM(total_registrations) AS t "
            "FROM ev_registrations WHERE vehicle_category='Two-Wheeler' "
            "GROUP BY state ORDER BY t DESC LIMIT 1"
        )
        if not tw_df.empty:
            tw_state = tw_df.iloc[0]["state"]
            tw_count = int(tw_df.iloc[0]["t"])
            insights.append({
                "type":  "top_2w_state",
                "icon":  "fa-motorcycle",
                "title": "Two-Wheeler EV Capital",
                "description": f"{tw_state} leads India in two-wheeler EV adoption.",
                "value": EVUtils_format(tw_count),
                "state": tw_state,
            })

    except Exception as exc:
        logger.warning("Partial insight generation error: %s", exc)

    return _to_python(insights)


def EVUtils_format(n: int) -> str:
    """Format large integers for display (1.2L, 3.4Cr, etc.)."""
    if n >= 10_000_000:
        return f"{n/10_000_000:.2f} Cr"
    if n >= 100_000:
        return f"{n/100_000:.1f} L"
    if n >= 1000:
        return f"{n/1000:.1f}K"
    return str(n)
