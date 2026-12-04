-- =============================================================================
-- FILE: 06_queries.sql
-- DATABASE: ev_adoption_db
-- PURPOSE: Six analytical SQL queries for the EV Adoption Analysis System
--
-- HOW TO RUN (individual query):
--   mysql -u root -p ev_adoption_db < 06_queries.sql
--   OR paste any individual QUERY block into MySQL Workbench / DBeaver.
-- =============================================================================

USE ev_adoption_db;

-- =============================================================================
-- QUERY 1: Total EV Registrations
-- Returns the grand total along with a per-category breakdown and
-- a sample-vs-verified split, so you always know data quality at a glance.
-- =============================================================================

SELECT '=== QUERY 1: Total EV Registrations ===' AS query_label;

SELECT
    -- Grand total
    SUM(total_registrations)                                                    AS grand_total_ev,

    -- By vehicle category
    SUM(CASE WHEN vehicle_category = 'Two-Wheeler'   THEN total_registrations ELSE 0 END) AS two_wheeler_total,
    SUM(CASE WHEN vehicle_category = 'Three-Wheeler' THEN total_registrations ELSE 0 END) AS three_wheeler_total,
    SUM(CASE WHEN vehicle_category = 'Four-Wheeler'  THEN total_registrations ELSE 0 END) AS four_wheeler_total,
    SUM(CASE WHEN vehicle_category = 'Bus'           THEN total_registrations ELSE 0 END) AS bus_total,

    -- By electric drive type
    SUM(CASE WHEN vehicle_type = 'BEV'  THEN total_registrations ELSE 0 END)   AS bev_total,
    SUM(CASE WHEN vehicle_type = 'PHEV' THEN total_registrations ELSE 0 END)   AS phev_total,

    -- Data quality split
    SUM(CASE WHEN is_verified = 1 THEN total_registrations ELSE 0 END)         AS verified_registrations,
    SUM(CASE WHEN is_verified = 0 THEN total_registrations ELSE 0 END)         AS sample_registrations,
    COUNT(DISTINCT CONCAT(state, city))                                         AS city_state_combos,
    COUNT(DISTINCT registration_year)                                           AS years_covered,
    MIN(registration_year)                                                      AS earliest_year,
    MAX(registration_year)                                                      AS latest_year

FROM ev_registrations;


-- =============================================================================
-- QUERY 2: State-wise EV Adoption
-- Returns every state with per-category breakdown, charging station count,
-- and share of national total — ordered by highest EV registrations first.
-- =============================================================================

SELECT '=== QUERY 2: State-wise EV Adoption ===' AS query_label;

WITH state_totals AS (
    SELECT
        r.state,
        s.region,
        SUM(r.total_registrations)                                                       AS total_ev,
        SUM(CASE WHEN r.vehicle_category = 'Two-Wheeler'   THEN r.total_registrations ELSE 0 END) AS two_wheeler,
        SUM(CASE WHEN r.vehicle_category = 'Three-Wheeler' THEN r.total_registrations ELSE 0 END) AS three_wheeler,
        SUM(CASE WHEN r.vehicle_category = 'Four-Wheeler'  THEN r.total_registrations ELSE 0 END) AS four_wheeler,
        SUM(CASE WHEN r.vehicle_category = 'Bus'           THEN r.total_registrations ELSE 0 END) AS bus_ev
    FROM ev_registrations r
    LEFT JOIN states s ON s.state_name = r.state
    GROUP BY r.state, s.region
),
national_total AS (
    SELECT SUM(total_registrations) AS nat_total FROM ev_registrations
),
charging AS (
    SELECT state, SUM(station_count) AS total_chargers
    FROM charging_stations
    GROUP BY state
)
SELECT
    st.state,
    st.region,
    st.total_ev,
    st.two_wheeler,
    st.three_wheeler,
    st.four_wheeler,
    st.bus_ev,
    COALESCE(cs.total_chargers, 0)                                              AS total_charger_points,
    ROUND(st.total_ev / nt.nat_total * 100, 2)                                  AS national_share_pct
FROM state_totals st
CROSS JOIN national_total nt
LEFT JOIN charging cs ON cs.state = st.state
ORDER BY st.total_ev DESC;


-- =============================================================================
-- QUERY 3: Year-wise EV Growth
-- Returns annual totals with absolute growth (delta) and
-- Year-over-Year percentage change.
-- =============================================================================

SELECT '=== QUERY 3: Year-wise EV Growth ===' AS query_label;

WITH yearly AS (
    SELECT
        registration_year                                                                AS `year`,
        SUM(total_registrations)                                                         AS total_ev,
        SUM(CASE WHEN vehicle_category = 'Two-Wheeler'   THEN total_registrations ELSE 0 END) AS two_wheeler,
        SUM(CASE WHEN vehicle_category = 'Three-Wheeler' THEN total_registrations ELSE 0 END) AS three_wheeler,
        SUM(CASE WHEN vehicle_category = 'Four-Wheeler'  THEN total_registrations ELSE 0 END) AS four_wheeler,
        SUM(CASE WHEN vehicle_category = 'Bus'           THEN total_registrations ELSE 0 END) AS bus_ev
    FROM ev_registrations
    GROUP BY registration_year
),
with_lag AS (
    SELECT
        y.*,
        LAG(y.total_ev) OVER (ORDER BY y.year)   AS prev_year_total
    FROM yearly y
)
SELECT
    `year`,
    total_ev,
    two_wheeler,
    three_wheeler,
    four_wheeler,
    bus_ev,
    total_ev - COALESCE(prev_year_total, 0)                                     AS yoy_absolute_growth,
    CASE
        WHEN prev_year_total IS NULL OR prev_year_total = 0 THEN NULL
        ELSE ROUND((total_ev - prev_year_total) / prev_year_total * 100, 2)
    END                                                                          AS yoy_pct_growth
FROM with_lag
ORDER BY `year`;


-- =============================================================================
-- QUERY 4: Top 10 EV-Adopting States
-- Ranks states by cumulative EV registrations and calculates
-- YoY growth between the two most recent years.
-- =============================================================================

SELECT '=== QUERY 4: Top 10 EV-Adopting States ===' AS query_label;

WITH state_cum AS (
    SELECT
        state,
        SUM(total_registrations) AS total_ev
    FROM ev_registrations
    GROUP BY state
    ORDER BY total_ev DESC
    LIMIT 10
),
national AS (
    SELECT SUM(total_registrations) AS nat_total FROM ev_registrations
),
-- Latest two years available
latest_years AS (
    SELECT registration_year
    FROM ev_registrations
    GROUP BY registration_year
    ORDER BY registration_year DESC
    LIMIT 2
),
year_pivot AS (
    SELECT
        r.state,
        SUM(CASE WHEN r.registration_year = (SELECT MAX(registration_year) FROM latest_years)
                 THEN r.total_registrations ELSE 0 END)   AS latest_year_ev,
        SUM(CASE WHEN r.registration_year = (SELECT MIN(registration_year) FROM latest_years)
                 THEN r.total_registrations ELSE 0 END)   AS prev_year_ev
    FROM ev_registrations r
    WHERE r.state IN (SELECT state FROM state_cum)
    GROUP BY r.state
)
SELECT
    ROW_NUMBER() OVER (ORDER BY sc.total_ev DESC)           AS `rank`,
    sc.state,
    sc.total_ev,
    ROUND(sc.total_ev / n.nat_total * 100, 2)               AS national_share_pct,
    yp.latest_year_ev,
    yp.prev_year_ev,
    CASE
        WHEN yp.prev_year_ev = 0 THEN NULL
        ELSE ROUND((yp.latest_year_ev - yp.prev_year_ev) / yp.prev_year_ev * 100, 1)
    END                                                      AS yoy_pct_growth
FROM state_cum sc
CROSS JOIN national n
LEFT JOIN year_pivot yp ON yp.state = sc.state
ORDER BY sc.total_ev DESC;


-- =============================================================================
-- QUERY 5: Vehicle Category Distribution
-- Returns count, percentage of total, and BEV vs PHEV split per category.
-- =============================================================================

SELECT '=== QUERY 5: Vehicle Category Distribution ===' AS query_label;

WITH cat_totals AS (
    SELECT
        vehicle_category,
        SUM(total_registrations)                                                        AS category_total,
        SUM(CASE WHEN vehicle_type = 'BEV'  THEN total_registrations ELSE 0 END)       AS bev_count,
        SUM(CASE WHEN vehicle_type = 'PHEV' THEN total_registrations ELSE 0 END)       AS phev_count,
        COUNT(DISTINCT ev_brand)                                                        AS distinct_brands,
        COUNT(DISTINCT CONCAT(state, city))                                             AS city_state_combos
    FROM ev_registrations
    GROUP BY vehicle_category
),
grand AS (
    SELECT SUM(total_registrations) AS total FROM ev_registrations
)
SELECT
    ct.vehicle_category,
    ct.category_total,
    ROUND(ct.category_total / g.total * 100, 2)                                 AS pct_of_total,
    ct.bev_count,
    ct.phev_count,
    ROUND(ct.bev_count  / NULLIF(ct.category_total, 0) * 100, 1)               AS bev_share_pct,
    ct.distinct_brands,
    ct.city_state_combos
FROM cat_totals ct
CROSS JOIN grand g
ORDER BY ct.category_total DESC;


-- =============================================================================
-- QUERY 6: City-wise Charging Station Analysis
-- Returns each city with total charger points, station count,
-- charger type variety, years active, and EV registrations in the same city.
-- =============================================================================

SELECT '=== QUERY 6: City-wise Charging Station Analysis ===' AS query_label;

WITH city_ev AS (
    -- Total EVs registered in each city (all years)
    SELECT
        state,
        city,
        SUM(total_registrations) AS city_ev_count
    FROM ev_registrations
    GROUP BY state, city
),
city_cs AS (
    -- Charging station metrics per city
    SELECT
        state,
        city,
        COUNT(DISTINCT station_name)                                                AS distinct_stations,
        SUM(station_count)                                                          AS total_charger_points,
        COUNT(DISTINCT charger_type)                                                AS charger_type_variety,
        GROUP_CONCAT(DISTINCT charger_type ORDER BY charger_type SEPARATOR ' | ')  AS charger_types,
        COUNT(DISTINCT operator)                                                    AS operators,
        MIN(installation_year)                                                      AS first_installed,
        MAX(installation_year)                                                      AS latest_installed
    FROM charging_stations
    GROUP BY state, city
)
SELECT
    cs.state,
    cs.city,
    cs.distinct_stations,
    cs.total_charger_points,
    cs.charger_type_variety,
    cs.charger_types,
    cs.operators,
    cs.first_installed,
    cs.latest_installed,
    COALESCE(ev.city_ev_count, 0)                                                AS city_ev_registrations,
    CASE
        WHEN COALESCE(ev.city_ev_count, 0) = 0 THEN NULL
        ELSE ROUND(cs.total_charger_points / ev.city_ev_count * 10000, 2)
    END                                                                           AS chargers_per_10k_evs
FROM city_cs cs
LEFT JOIN city_ev ev ON ev.state = cs.state AND ev.city = cs.city
ORDER BY cs.total_charger_points DESC;


-- =============================================================================
-- BONUS QUERY A: Brand Market Share (top 15)
-- =============================================================================

SELECT '=== BONUS A: Top 15 EV Brands by Registrations ===' AS query_label;

SELECT
    ev_brand,
    vehicle_category,
    SUM(total_registrations)                                                    AS total_registered,
    COUNT(DISTINCT state)                                                       AS states_present,
    MIN(registration_year)                                                      AS entry_year,
    MAX(registration_year)                                                      AS latest_year
FROM ev_registrations
GROUP BY ev_brand, vehicle_category
ORDER BY total_registered DESC
LIMIT 15;


-- =============================================================================
-- BONUS QUERY B: Region-wise EV adoption
-- =============================================================================

SELECT '=== BONUS B: Region-wise EV Adoption ===' AS query_label;

SELECT
    s.region,
    COUNT(DISTINCT r.state)          AS states,
    SUM(r.total_registrations)       AS total_ev,
    ROUND(SUM(r.total_registrations) /
          (SELECT SUM(total_registrations) FROM ev_registrations) * 100, 2)    AS national_share_pct,
    SUM(CASE WHEN r.vehicle_category = 'Two-Wheeler'   THEN r.total_registrations ELSE 0 END) AS two_wheeler,
    SUM(CASE WHEN r.vehicle_category = 'Four-Wheeler'  THEN r.total_registrations ELSE 0 END) AS four_wheeler
FROM ev_registrations r
JOIN states s ON s.state_name = r.state
GROUP BY s.region
ORDER BY total_ev DESC;
