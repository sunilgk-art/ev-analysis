-- =============================================================================
-- FILE: 02_seed_states.sql
-- DATABASE: ev_adoption_db  →  TABLE: states
-- DATA TYPE: REFERENCE DATA (not sample — these are the actual 28 states + 8 UTs)
--
-- SOURCE: Constitution of India / Census 2011 / Delimitation Order
-- HOW TO IMPORT:
--   mysql -u root -p ev_adoption_db < 02_seed_states.sql
-- =============================================================================

USE ev_adoption_db;

-- Truncate first so the script is idempotent (safe to re-run)
-- TRUNCATE also resets AUTO_INCREMENT which keeps IDs stable.
SET foreign_key_checks = 0;
TRUNCATE TABLE states;
SET foreign_key_checks = 1;

-- ── 28 States ─────────────────────────────────────────────────────────────────
INSERT INTO states (state_name, state_code, region) VALUES

-- North India
('Delhi',                 'DL', 'Union Territory'),   -- 1
('Haryana',               'HR', 'North'),              -- 2
('Himachal Pradesh',      'HP', 'North'),              -- 3
('Jammu & Kashmir',       'JK', 'Union Territory'),    -- 4
('Ladakh',                'LA', 'Union Territory'),    -- 5
('Punjab',                'PB', 'North'),              -- 6
('Rajasthan',             'RJ', 'North'),              -- 7
('Uttarakhand',           'UK', 'North'),              -- 8
('Uttar Pradesh',         'UP', 'North'),              -- 9
('Chandigarh',            'CH', 'Union Territory'),    -- 10

-- South India
('Andhra Pradesh',        'AP', 'South'),              -- 11
('Goa',                   'GA', 'South'),              -- 12
('Karnataka',             'KA', 'South'),              -- 13
('Kerala',                'KL', 'South'),              -- 14
('Lakshadweep',           'LD', 'Union Territory'),    -- 15
('Puducherry',            'PY', 'Union Territory'),    -- 16
('Tamil Nadu',            'TN', 'South'),              -- 17
('Telangana',             'TS', 'South'),              -- 18

-- East India
('Andaman & Nicobar',     'AN', 'Union Territory'),    -- 19
('Bihar',                 'BR', 'East'),               -- 20
('Jharkhand',             'JH', 'East'),               -- 21
('Odisha',                'OR', 'East'),               -- 22
('West Bengal',           'WB', 'East'),               -- 23

-- West India
('Dadra & Nagar Haveli',  'DN', 'Union Territory'),    -- 24
('Daman & Diu',           'DD', 'Union Territory'),    -- 25
('Gujarat',               'GJ', 'West'),               -- 26
('Maharashtra',           'MH', 'West'),               -- 27

-- Central India
('Chhattisgarh',          'CG', 'Central'),            -- 28
('Madhya Pradesh',        'MP', 'Central'),            -- 29

-- North-East India
('Arunachal Pradesh',     'AR', 'North-East'),         -- 30
('Assam',                 'AS', 'North-East'),         -- 31
('Manipur',               'MN', 'North-East'),         -- 32
('Meghalaya',             'ML', 'North-East'),         -- 33
('Mizoram',               'MZ', 'North-East'),         -- 34
('Nagaland',              'NL', 'North-East'),         -- 35
('Sikkim',                'SK', 'North-East'),         -- 36
('Tripura',               'TR', 'North-East');         -- 37

-- Verify
SELECT COUNT(*) AS total_states_inserted FROM states;
SELECT region, COUNT(*) AS count FROM states GROUP BY region ORDER BY region;
