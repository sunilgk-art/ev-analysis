-- =============================================================================
-- FILE: 01_schema.sql
-- DATABASE: ev_adoption_db
-- PURPOSE: Electric Vehicle Adoption Analysis System — Full DDL
--
-- EXECUTION ORDER:
--   1. 01_schema.sql        ← this file (run first)
--   2. 02_seed_states.sql
--   3. 03_seed_ev_brands.sql
--   4. 04_seed_ev_registrations.sql
--   5. 05_seed_charging_stations.sql
--
-- NOTES:
--   • All sample data is clearly marked.
--   • Schema is designed so official government CSV/Excel datasets
--     (VAHAN portal, MoRTH, BEE) can be bulk-loaded via LOAD DATA
--     without structural changes.
--   • Timestamps (created_at / updated_at) are included on every
--     table so incremental imports can be tracked.
-- =============================================================================

-- ── Safety guards ─────────────────────────────────────────────────────────────
SET NAMES utf8mb4;
SET time_zone = '+05:30';        -- IST
SET SQL_MODE = 'STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
SET foreign_key_checks = 0;      -- disable while creating tables

-- ── Create & use database ─────────────────────────────────────────────────────
CREATE DATABASE IF NOT EXISTS ev_adoption_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci
  COMMENT 'Electric Vehicle Adoption Analysis System';

USE ev_adoption_db;

-- =============================================================================
-- TABLE 1: states
-- Reference table — one row per Indian state / Union Territory.
-- Designed to match VAHAN / MoRTH state codes.
-- =============================================================================
CREATE TABLE IF NOT EXISTS states (
    id          TINYINT UNSIGNED NOT NULL AUTO_INCREMENT   COMMENT 'Surrogate PK',
    state_name  VARCHAR(100)     NOT NULL                  COMMENT 'Full official state/UT name',
    state_code  CHAR(2)          NOT NULL                  COMMENT 'Two-letter ISO-like state code',
    region      ENUM(
                  'North', 'South', 'East', 'West',
                  'Central', 'North-East', 'Union Territory'
                )                NOT NULL                  COMMENT 'Geographical region',
    is_active   TINYINT(1)       NOT NULL DEFAULT 1        COMMENT '1 = active, 0 = deprecated',
    created_at  TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP
                                          ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE  KEY uq_state_name (state_name),
    UNIQUE  KEY uq_state_code (state_code),
    INDEX   ix_region         (region)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COMMENT='Reference table: Indian states and Union Territories';


-- =============================================================================
-- TABLE 2: ev_brands
-- Reference table — EV manufacturers and their primary vehicle category.
-- New brands can be added here without touching ev_registrations.
-- =============================================================================
CREATE TABLE IF NOT EXISTS ev_brands (
    id               SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Surrogate PK',
    brand_name       VARCHAR(100)      NOT NULL                COMMENT 'Official brand / OEM name',
    vehicle_category ENUM(
                       'Two-Wheeler', 'Three-Wheeler',
                       'Four-Wheeler', 'Bus', 'Other'
                     )                 NOT NULL                COMMENT 'Primary vehicle category',
    country_of_origin VARCHAR(60)      NOT NULL DEFAULT 'India' COMMENT 'HQ country',
    is_active        TINYINT(1)        NOT NULL DEFAULT 1       COMMENT '1 = active',
    created_at       TIMESTAMP         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP         NOT NULL DEFAULT CURRENT_TIMESTAMP
                                               ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE  KEY uq_brand_name (brand_name),
    INDEX   ix_brand_category (vehicle_category)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COMMENT='Reference table: EV manufacturers';


-- =============================================================================
-- TABLE 3: ev_registrations
-- Fact table — one row per (state, city, year, vehicle_category, vehicle_type,
-- brand) aggregation bucket.
--
-- Government data import note:
--   VAHAN data exports typically come as:
--     State | District/City | Year | Vehicle Category | Fuel Type | Count
--   Map columns to: state_id (lookup), city, registration_year,
--   vehicle_category, vehicle_type, brand_id (lookup), total_registrations.
-- =============================================================================
CREATE TABLE IF NOT EXISTS ev_registrations (
    id                  INT UNSIGNED  NOT NULL AUTO_INCREMENT  COMMENT 'Surrogate PK',

    -- Dimension FK references (allow NULL so raw imports can be loaded first
    -- and resolved in a second pass with UPDATE … JOIN)
    state_id            TINYINT UNSIGNED                       COMMENT 'FK → states.id',
    brand_id            SMALLINT UNSIGNED                      COMMENT 'FK → ev_brands.id (nullable: unknown brand)',

    -- Dimension denormalised values (kept for query performance & raw-import ease)
    state               VARCHAR(100) NOT NULL                  COMMENT 'State/UT name (denormalised copy)',
    city                VARCHAR(100) NOT NULL DEFAULT 'Unknown' COMMENT 'City / district name',
    registration_year   SMALLINT     NOT NULL                  COMMENT 'Calendar year (e.g. 2023)',
    vehicle_category    ENUM(
                          'Two-Wheeler','Three-Wheeler',
                          'Four-Wheeler','Bus','Other'
                        )            NOT NULL                  COMMENT 'Vehicle segment',
    vehicle_type        ENUM(
                          'BEV','PHEV','FCEV','Hybrid','Unknown'
                        )            NOT NULL DEFAULT 'BEV'    COMMENT 'Battery Electric / Plug-in Hybrid / Fuel Cell',
    ev_brand            VARCHAR(100) NOT NULL DEFAULT 'Unknown' COMMENT 'Brand name (denormalised copy)',
    total_registrations INT UNSIGNED NOT NULL DEFAULT 0        COMMENT 'Registration count for this bucket',

    -- Audit
    data_source         VARCHAR(60)  NOT NULL DEFAULT 'Sample' COMMENT '"Sample", "VAHAN", "MoRTH", "State-RTO" etc.',
    is_verified         TINYINT(1)   NOT NULL DEFAULT 0        COMMENT '1 = verified against official source',
    created_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
                                              ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    -- Prevent double-counting when re-importing the same slice
    UNIQUE KEY uq_ev_reg (state, city, registration_year, vehicle_category, vehicle_type, ev_brand),

    -- FK constraints
    CONSTRAINT fk_ev_reg_state
        FOREIGN KEY (state_id) REFERENCES states (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_ev_reg_brand
        FOREIGN KEY (brand_id) REFERENCES ev_brands (id)
        ON UPDATE CASCADE ON DELETE SET NULL,

    -- Query indexes
    INDEX ix_ev_state        (state),
    INDEX ix_ev_year         (registration_year),
    INDEX ix_ev_category     (vehicle_category),
    INDEX ix_ev_state_year   (state, registration_year),
    INDEX ix_ev_city         (city),
    INDEX ix_ev_brand        (ev_brand),
    INDEX ix_ev_verified     (is_verified),
    INDEX ix_ev_data_source  (data_source)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COMMENT='Fact table: EV registrations by state/city/year/category/brand';


-- =============================================================================
-- TABLE 4: charging_stations
-- Fact table — one row per named station / installation bucket.
--
-- Government data import note:
--   BEE / MoP data exports typically come as:
--     State | City | Station Name | Type | Charger Count | Year
--   Map to: state_id (lookup), state (copy), city, station_name,
--   charger_type, station_count, installation_year.
-- =============================================================================
CREATE TABLE IF NOT EXISTS charging_stations (
    id                MEDIUMINT UNSIGNED NOT NULL AUTO_INCREMENT  COMMENT 'Surrogate PK',

    -- Dimension FK
    state_id          TINYINT UNSIGNED                            COMMENT 'FK → states.id',

    -- Dimension values
    state             VARCHAR(100) NOT NULL                       COMMENT 'State/UT name (denormalised)',
    city              VARCHAR(100) NOT NULL DEFAULT 'Unknown'     COMMENT 'City / district',
    station_name      VARCHAR(200) NOT NULL DEFAULT 'Unknown'     COMMENT 'Station/hub name',
    charger_type      ENUM(
                        'AC Slow (Type 2)',
                        'DC Fast (CCS)',
                        'DC CHAdeMO',
                        'Bharat AC-001',
                        'Bharat DC-001',
                        'Other'
                      )            NOT NULL DEFAULT 'Other'       COMMENT 'Charger standard',
    station_count     SMALLINT UNSIGNED NOT NULL DEFAULT 1        COMMENT 'Number of charging points at this location',
    installation_year SMALLINT     NOT NULL                       COMMENT 'Year the station was commissioned',
    operator          VARCHAR(100) NOT NULL DEFAULT 'Unknown'     COMMENT 'Charging network / operator name',

    -- Audit
    data_source       VARCHAR(60)  NOT NULL DEFAULT 'Sample'      COMMENT '"Sample", "BEE", "MoP", "State-EDA" etc.',
    is_verified       TINYINT(1)   NOT NULL DEFAULT 0             COMMENT '1 = verified against official source',
    created_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
                                            ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    -- Prevent duplicate station entries on re-import
    UNIQUE KEY uq_cs_station (state, city, station_name, charger_type, installation_year),

    -- FK
    CONSTRAINT fk_cs_state
        FOREIGN KEY (state_id) REFERENCES states (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    -- Query indexes
    INDEX ix_cs_state          (state),
    INDEX ix_cs_city           (city),
    INDEX ix_cs_year           (installation_year),
    INDEX ix_cs_charger_type   (charger_type),
    INDEX ix_cs_state_city     (state, city),
    INDEX ix_cs_operator       (operator),
    INDEX ix_cs_data_source    (data_source)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COMMENT='Fact table: EV charging stations by state/city/type/year';


-- ── Re-enable FK checks ───────────────────────────────────────────────────────
SET foreign_key_checks = 1;


-- =============================================================================
-- VIEWS  (convenience views used by the Flask API)
-- =============================================================================

-- View: state-wise total EV registrations
CREATE OR REPLACE VIEW vw_state_ev_totals AS
SELECT
    r.state,
    s.region,
    SUM(r.total_registrations)                               AS total_ev,
    SUM(CASE WHEN r.vehicle_category = 'Two-Wheeler'   THEN r.total_registrations ELSE 0 END) AS two_wheeler,
    SUM(CASE WHEN r.vehicle_category = 'Three-Wheeler' THEN r.total_registrations ELSE 0 END) AS three_wheeler,
    SUM(CASE WHEN r.vehicle_category = 'Four-Wheeler'  THEN r.total_registrations ELSE 0 END) AS four_wheeler,
    SUM(CASE WHEN r.vehicle_category = 'Bus'           THEN r.total_registrations ELSE 0 END) AS bus_heavy
FROM ev_registrations r
LEFT JOIN states s ON s.state_name = r.state
GROUP BY r.state, s.region;

-- View: year-wise totals
CREATE OR REPLACE VIEW vw_year_ev_totals AS
SELECT
    registration_year                AS `year`,
    SUM(total_registrations)         AS total_ev,
    SUM(CASE WHEN vehicle_category = 'Two-Wheeler'   THEN total_registrations ELSE 0 END) AS two_wheeler,
    SUM(CASE WHEN vehicle_category = 'Three-Wheeler' THEN total_registrations ELSE 0 END) AS three_wheeler,
    SUM(CASE WHEN vehicle_category = 'Four-Wheeler'  THEN total_registrations ELSE 0 END) AS four_wheeler,
    SUM(CASE WHEN vehicle_category = 'Bus'           THEN total_registrations ELSE 0 END) AS bus_heavy
FROM ev_registrations
GROUP BY registration_year
ORDER BY registration_year;

-- View: brand-level totals
CREATE OR REPLACE VIEW vw_brand_ev_totals AS
SELECT
    ev_brand,
    vehicle_category,
    SUM(total_registrations) AS total_ev
FROM ev_registrations
GROUP BY ev_brand, vehicle_category
ORDER BY total_ev DESC;

-- View: city-level charging station summary
CREATE OR REPLACE VIEW vw_city_charging AS
SELECT
    state,
    city,
    COUNT(DISTINCT station_name)        AS station_locations,
    SUM(station_count)                  AS total_charger_points,
    GROUP_CONCAT(DISTINCT charger_type ORDER BY charger_type SEPARATOR ', ') AS charger_types,
    MIN(installation_year)              AS first_installed,
    MAX(installation_year)              AS last_installed
FROM charging_stations
GROUP BY state, city
ORDER BY total_charger_points DESC;


-- =============================================================================
-- SCHEMA VERIFY — confirm expected object count
-- =============================================================================
SELECT
    table_name,
    table_rows,
    table_comment
FROM information_schema.tables
WHERE table_schema = 'ev_adoption_db'
  AND table_type   = 'BASE TABLE'
ORDER BY table_name;
