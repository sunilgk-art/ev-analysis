-- =============================================================================
-- FILE: 05_seed_charging_stations.sql
-- DATABASE: ev_adoption_db  →  TABLE: charging_stations
--
-- ╔══════════════════════════════════════════════════════════════════════════╗
-- ║  ⚠  THIS IS SAMPLE / ILLUSTRATIVE DATA                                  ║
-- ║                                                                          ║
-- ║  Station names are illustrative. Counts reflect approximate public       ║
-- ║  infrastructure levels for 2024 (not official government figures).       ║
-- ║                                                                          ║
-- ║  To replace with real data:                                              ║
-- ║    1. Download BEE / MoP / State-EDA charging station datasets.          ║
-- ║    2. Set data_source = 'BEE' (or 'MoP') and is_verified = 1.           ║
-- ║    3. Run: DELETE FROM charging_stations WHERE data_source = 'Sample';   ║
-- ║       before loading official data.                                      ║
-- ╚══════════════════════════════════════════════════════════════════════════╝
--
-- HOW TO IMPORT:
--   mysql -u root -p ev_adoption_db < 05_seed_charging_stations.sql
-- =============================================================================

USE ev_adoption_db;

-- Helper procedure ─────────────────────────────────────────────────────────────
DELIMITER $$
DROP PROCEDURE IF EXISTS ins_cs $$
CREATE PROCEDURE ins_cs(
    p_state        VARCHAR(100),
    p_city         VARCHAR(100),
    p_name         VARCHAR(200),
    p_type         VARCHAR(50),
    p_count        SMALLINT,
    p_year         SMALLINT,
    p_operator     VARCHAR(100)
)
BEGIN
    INSERT INTO charging_stations
        (state_id, state, city, station_name, charger_type,
         station_count, installation_year, operator,
         data_source, is_verified)
    VALUES (
        (SELECT id FROM states WHERE state_name = p_state LIMIT 1),
        p_state, p_city, p_name, p_type,
        p_count, p_year, p_operator,
        'Sample', 0
    )
    ON DUPLICATE KEY UPDATE
        station_count     = VALUES(station_count),
        operator          = VALUES(operator),
        updated_at        = CURRENT_TIMESTAMP;
END $$
DELIMITER ;

-- =============================================================================
-- SECTION 1 — MAHARASHTRA
-- =============================================================================
-- Mumbai
CALL ins_cs('Maharashtra','Mumbai',    'BKC EV Hub',               'DC Fast (CCS)',      24, 2022, 'Tata Power EV');
CALL ins_cs('Maharashtra','Mumbai',    'BKC EV Hub',               'AC Slow (Type 2)',   16, 2022, 'Tata Power EV');
CALL ins_cs('Maharashtra','Mumbai',    'Worli Navi Hub',           'DC Fast (CCS)',       8, 2023, 'Ather Grid');
CALL ins_cs('Maharashtra','Mumbai',    'Worli Navi Hub',           'Bharat DC-001',      12, 2023, 'Ather Grid');
CALL ins_cs('Maharashtra','Mumbai',    'Andheri West EV Point',    'AC Slow (Type 2)',   20, 2022, 'ChargeZone');
CALL ins_cs('Maharashtra','Mumbai',    'Andheri West EV Point',    'DC Fast (CCS)',       6, 2022, 'ChargeZone');
CALL ins_cs('Maharashtra','Mumbai',    'Thane Station Supercharger','DC Fast (CCS)',     12, 2023, 'Statiq');
CALL ins_cs('Maharashtra','Mumbai',    'Borivali EV Park',         'Bharat AC-001',      30, 2024, 'REIL');
CALL ins_cs('Maharashtra','Mumbai',    'Dadar EV Station',         'AC Slow (Type 2)',   16, 2024, 'ChargeZone');
CALL ins_cs('Maharashtra','Mumbai',    'Colaba Charging Hub',      'DC Fast (CCS)',      10, 2023, 'Tata Power EV');
-- Pune
CALL ins_cs('Maharashtra','Pune',      'Hinjawadi Tech Park EV',   'DC Fast (CCS)',      18, 2022, 'Ather Grid');
CALL ins_cs('Maharashtra','Pune',      'Hinjawadi Tech Park EV',   'AC Slow (Type 2)',   24, 2022, 'Ather Grid');
CALL ins_cs('Maharashtra','Pune',      'Kothrud EV Hub',           'DC Fast (CCS)',       8, 2023, 'ChargeZone');
CALL ins_cs('Maharashtra','Pune',      'Baner EV Point',           'AC Slow (Type 2)',   16, 2023, 'Statiq');
CALL ins_cs('Maharashtra','Pune',      'Viman Nagar Fast Charge',  'DC Fast (CCS)',      10, 2024, 'Tata Power EV');
CALL ins_cs('Maharashtra','Pune',      'Hadapsar EV Station',      'Bharat AC-001',      20, 2024, 'REIL');
-- Nagpur
CALL ins_cs('Maharashtra','Nagpur',    'Nagpur Central EV Hub',    'DC Fast (CCS)',      12, 2023, 'Tata Power EV');
CALL ins_cs('Maharashtra','Nagpur',    'Nagpur Central EV Hub',    'AC Slow (Type 2)',   16, 2023, 'Tata Power EV');
CALL ins_cs('Maharashtra','Nagpur',    'Sitabuldi EV Point',       'Bharat AC-001',      24, 2024, 'ChargeZone');
-- Nashik
CALL ins_cs('Maharashtra','Nashik',    'Nashik Road EV Hub',       'AC Slow (Type 2)',   12, 2023, 'ChargeZone');
CALL ins_cs('Maharashtra','Nashik',    'Nashik Road EV Hub',       'DC Fast (CCS)',       6, 2023, 'ChargeZone');

-- =============================================================================
-- SECTION 2 — DELHI
-- =============================================================================
CALL ins_cs('Delhi','New Delhi',       'Connaught Place Supercharger','DC Fast (CCS)',   16, 2021, 'Tata Power EV');
CALL ins_cs('Delhi','New Delhi',       'Connaught Place Supercharger','AC Slow (Type 2)',20, 2021, 'Tata Power EV');
CALL ins_cs('Delhi','New Delhi',       'Delhi Metro EV Hub NDLS',  'DC Fast (CCS)',      24, 2022, 'ChargeZone');
CALL ins_cs('Delhi','New Delhi',       'Delhi Metro EV Hub NDLS',  'Bharat DC-001',      30, 2022, 'ChargeZone');
CALL ins_cs('Delhi','New Delhi',       'IGI Airport EV Zone',      'DC Fast (CCS)',      20, 2022, 'Statiq');
CALL ins_cs('Delhi','New Delhi',       'IGI Airport EV Zone',      'AC Slow (Type 2)',   30, 2022, 'Statiq');
CALL ins_cs('Delhi','South Delhi',     'Saket Select City Walk EV','DC Fast (CCS)',      12, 2022, 'Ather Grid');
CALL ins_cs('Delhi','South Delhi',     'Saket Select City Walk EV','AC Slow (Type 2)',   16, 2022, 'Ather Grid');
CALL ins_cs('Delhi','New Delhi',       'Rajpath EV Corridor',      'DC Fast (CCS)',      18, 2023, 'REIL');
CALL ins_cs('Delhi','West Delhi',      'Janakpuri Fast Charge',    'DC Fast (CCS)',      10, 2023, 'ChargeZone');
CALL ins_cs('Delhi','West Delhi',      'Janakpuri Fast Charge',    'Bharat AC-001',      20, 2023, 'ChargeZone');
CALL ins_cs('Delhi','New Delhi',       'Rohini EV Hub',            'AC Slow (Type 2)',   24, 2024, 'Tata Power EV');
CALL ins_cs('Delhi','East Delhi',      'Preet Vihar EV Station',   'Bharat AC-001',      18, 2024, 'REIL');
CALL ins_cs('Delhi','New Delhi',       'Lajpat Nagar EV Park',     'DC Fast (CCS)',       8, 2024, 'Statiq');

-- =============================================================================
-- SECTION 3 — KARNATAKA
-- =============================================================================
-- Bengaluru
CALL ins_cs('Karnataka','Bengaluru',   'Whitefield EV Hub',        'DC Fast (CCS)',      20, 2021, 'Ather Grid');
CALL ins_cs('Karnataka','Bengaluru',   'Whitefield EV Hub',        'AC Slow (Type 2)',   30, 2021, 'Ather Grid');
CALL ins_cs('Karnataka','Bengaluru',   'Electronic City Charge',   'DC Fast (CCS)',      18, 2022, 'ChargeZone');
CALL ins_cs('Karnataka','Bengaluru',   'Electronic City Charge',   'Bharat DC-001',      24, 2022, 'ChargeZone');
CALL ins_cs('Karnataka','Bengaluru',   'Koramangala EV Zone',      'DC Fast (CCS)',      14, 2022, 'Tata Power EV');
CALL ins_cs('Karnataka','Bengaluru',   'Indiranagar Fast Charge',  'DC Fast (CCS)',      10, 2023, 'Statiq');
CALL ins_cs('Karnataka','Bengaluru',   'HSR Layout EV Hub',        'AC Slow (Type 2)',   20, 2023, 'Ather Grid');
CALL ins_cs('Karnataka','Bengaluru',   'Marathahalli EV Station',  'DC Fast (CCS)',      12, 2023, 'ChargeZone');
CALL ins_cs('Karnataka','Bengaluru',   'KIA EV Supercharger',      'DC Fast (CCS)',      16, 2024, 'Statiq');
CALL ins_cs('Karnataka','Bengaluru',   'Yeswanthpur EV Park',      'Bharat AC-001',      30, 2024, 'REIL');
-- Mysuru
CALL ins_cs('Karnataka','Mysuru',      'Mysuru Palace EV Hub',     'AC Slow (Type 2)',   12, 2023, 'ChargeZone');
CALL ins_cs('Karnataka','Mysuru',      'Mysuru Palace EV Hub',     'DC Fast (CCS)',       6, 2023, 'ChargeZone');
CALL ins_cs('Karnataka','Hubli',       'Hubli EV Station',         'Bharat AC-001',      16, 2024, 'REIL');

-- =============================================================================
-- SECTION 4 — TAMIL NADU
-- =============================================================================
CALL ins_cs('Tamil Nadu','Chennai',    'Anna Salai EV Hub',        'DC Fast (CCS)',      20, 2022, 'Tata Power EV');
CALL ins_cs('Tamil Nadu','Chennai',    'Anna Salai EV Hub',        'AC Slow (Type 2)',   24, 2022, 'Tata Power EV');
CALL ins_cs('Tamil Nadu','Chennai',    'OMR IT Corridor EV',       'DC Fast (CCS)',      18, 2022, 'Ather Grid');
CALL ins_cs('Tamil Nadu','Chennai',    'Marina Beach EV Park',     'Bharat AC-001',      30, 2023, 'ChargeZone');
CALL ins_cs('Tamil Nadu','Chennai',    'T. Nagar EV Zone',         'DC Fast (CCS)',      12, 2023, 'Statiq');
CALL ins_cs('Tamil Nadu','Coimbatore', 'RS Puram EV Hub',          'AC Slow (Type 2)',   16, 2023, 'ChargeZone');
CALL ins_cs('Tamil Nadu','Coimbatore', 'RS Puram EV Hub',          'DC Fast (CCS)',       8, 2023, 'ChargeZone');
CALL ins_cs('Tamil Nadu','Madurai',    'Madurai Central EV Station','Bharat AC-001',     20, 2024, 'REIL');
CALL ins_cs('Tamil Nadu','Salem',      'Salem EV Hub',             'AC Slow (Type 2)',   12, 2024, 'ChargeZone');
CALL ins_cs('Tamil Nadu','Chennai',    'Velachery EV Fast Charge', 'DC Fast (CCS)',      16, 2024, 'Tata Power EV');

-- =============================================================================
-- SECTION 5 — GUJARAT
-- =============================================================================
CALL ins_cs('Gujarat','Ahmedabad',    'SG Highway EV Hub',         'DC Fast (CCS)',      18, 2022, 'Tata Power EV');
CALL ins_cs('Gujarat','Ahmedabad',    'SG Highway EV Hub',         'AC Slow (Type 2)',   24, 2022, 'Tata Power EV');
CALL ins_cs('Gujarat','Ahmedabad',    'CG Road EV Station',        'DC Fast (CCS)',      12, 2023, 'ChargeZone');
CALL ins_cs('Gujarat','Surat',        'Ring Road EV Hub',          'DC Fast (CCS)',      16, 2022, 'Ather Grid');
CALL ins_cs('Gujarat','Surat',        'Ring Road EV Hub',          'Bharat AC-001',      24, 2022, 'Ather Grid');
CALL ins_cs('Gujarat','Vadodara',     'Alkapuri EV Station',       'AC Slow (Type 2)',   16, 2023, 'ChargeZone');
CALL ins_cs('Gujarat','Rajkot',       'Rajkot EV Hub',             'Bharat AC-001',      20, 2024, 'REIL');
CALL ins_cs('Gujarat','Gandhinagar',  'Gift City EV Zone',         'DC Fast (CCS)',      20, 2023, 'Statiq');
CALL ins_cs('Gujarat','Gandhinagar',  'Gift City EV Zone',         'AC Slow (Type 2)',   30, 2023, 'Statiq');

-- =============================================================================
-- SECTION 6 — TELANGANA
-- =============================================================================
CALL ins_cs('Telangana','Hyderabad',   'HITEC City EV Hub',        'DC Fast (CCS)',      20, 2022, 'Ather Grid');
CALL ins_cs('Telangana','Hyderabad',   'HITEC City EV Hub',        'AC Slow (Type 2)',   24, 2022, 'Ather Grid');
CALL ins_cs('Telangana','Hyderabad',   'Gachibowli EV Zone',       'DC Fast (CCS)',      14, 2022, 'ChargeZone');
CALL ins_cs('Telangana','Hyderabad',   'Jubilee Hills EV Station', 'AC Slow (Type 2)',   16, 2023, 'Tata Power EV');
CALL ins_cs('Telangana','Hyderabad',   'LB Nagar EV Hub',          'Bharat AC-001',      24, 2023, 'REIL');
CALL ins_cs('Telangana','Hyderabad',   'Secunderabad EV Park',     'DC Fast (CCS)',      12, 2024, 'Statiq');
CALL ins_cs('Telangana','Warangal',    'Warangal EV Station',      'Bharat AC-001',      16, 2024, 'ChargeZone');

-- =============================================================================
-- SECTION 7 — UTTAR PRADESH
-- =============================================================================
CALL ins_cs('Uttar Pradesh','Lucknow',   'Gomti Nagar EV Hub',     'DC Fast (CCS)',      14, 2022, 'ChargeZone');
CALL ins_cs('Uttar Pradesh','Lucknow',   'Gomti Nagar EV Hub',     'AC Slow (Type 2)',   20, 2022, 'ChargeZone');
CALL ins_cs('Uttar Pradesh','Noida',     'Noida Sector 18 EV',     'DC Fast (CCS)',      18, 2022, 'Tata Power EV');
CALL ins_cs('Uttar Pradesh','Noida',     'Noida Sector 18 EV',     'AC Slow (Type 2)',   24, 2022, 'Tata Power EV');
CALL ins_cs('Uttar Pradesh','Lucknow',   'Alambagh EV Station',    'Bharat AC-001',      24, 2023, 'REIL');
CALL ins_cs('Uttar Pradesh','Kanpur',    'Kanpur Central EV Hub',  'DC Fast (CCS)',      10, 2023, 'ChargeZone');
CALL ins_cs('Uttar Pradesh','Agra',      'Agra Taj EV Park',       'Bharat AC-001',      20, 2024, 'REIL');
CALL ins_cs('Uttar Pradesh','Varanasi',  'Varanasi Ghats EV Hub',  'AC Slow (Type 2)',   16, 2024, 'ChargeZone');

-- =============================================================================
-- SECTION 8 — RAJASTHAN
-- =============================================================================
CALL ins_cs('Rajasthan','Jaipur',     'MI Road EV Hub',            'DC Fast (CCS)',      14, 2022, 'ChargeZone');
CALL ins_cs('Rajasthan','Jaipur',     'MI Road EV Hub',            'AC Slow (Type 2)',   18, 2022, 'ChargeZone');
CALL ins_cs('Rajasthan','Jaipur',     'Mansarovar EV Station',     'Bharat AC-001',      24, 2023, 'REIL');
CALL ins_cs('Rajasthan','Jodhpur',    'Jodhpur Central EV Hub',    'AC Slow (Type 2)',   12, 2023, 'ChargeZone');
CALL ins_cs('Rajasthan','Udaipur',    'Udaipur EV Park',           'DC Fast (CCS)',       8, 2024, 'Statiq');

-- =============================================================================
-- SECTION 9 — KERALA
-- =============================================================================
CALL ins_cs('Kerala','Kochi',          'SmartCity Kochi EV Hub',   'DC Fast (CCS)',      18, 2022, 'ChargeZone');
CALL ins_cs('Kerala','Kochi',          'SmartCity Kochi EV Hub',   'AC Slow (Type 2)',   24, 2022, 'ChargeZone');
CALL ins_cs('Kerala','Kochi',          'Marine Drive EV Park',     'DC Fast (CCS)',       8, 2023, 'Tata Power EV');
CALL ins_cs('Kerala','Thiruvananthapuram','TVM Central EV Hub',    'DC Fast (CCS)',      10, 2023, 'Ather Grid');
CALL ins_cs('Kerala','Thiruvananthapuram','TVM Central EV Hub',    'AC Slow (Type 2)',   16, 2023, 'Ather Grid');
CALL ins_cs('Kerala','Kozhikode',      'Calicut EV Station',       'Bharat AC-001',      14, 2024, 'REIL');

-- =============================================================================
-- SECTION 10 — ANDHRA PRADESH
-- =============================================================================
CALL ins_cs('Andhra Pradesh','Visakhapatnam','RK Beach EV Hub',    'DC Fast (CCS)',      14, 2022, 'ChargeZone');
CALL ins_cs('Andhra Pradesh','Visakhapatnam','RK Beach EV Hub',    'AC Slow (Type 2)',   18, 2022, 'ChargeZone');
CALL ins_cs('Andhra Pradesh','Vijayawada',   'Krishna River EV Park','DC Fast (CCS)',    12, 2023, 'Tata Power EV');
CALL ins_cs('Andhra Pradesh','Tirupati',     'Tirupati EV Zone',   'Bharat AC-001',      20, 2024, 'REIL');

-- =============================================================================
-- SECTION 11 — PUNJAB
-- =============================================================================
CALL ins_cs('Punjab','Chandigarh',    'Sector 17 EV Hub',          'DC Fast (CCS)',      12, 2022, 'ChargeZone');
CALL ins_cs('Punjab','Chandigarh',    'Sector 17 EV Hub',          'AC Slow (Type 2)',   16, 2022, 'ChargeZone');
CALL ins_cs('Punjab','Ludhiana',      'Ludhiana EV Station',       'DC Fast (CCS)',      10, 2023, 'Tata Power EV');
CALL ins_cs('Punjab','Amritsar',      'Amritsar EV Hub',           'Bharat AC-001',      18, 2024, 'REIL');

-- =============================================================================
-- SECTION 12 — HARYANA
-- =============================================================================
CALL ins_cs('Haryana','Gurugram',     'Cyber Hub EV Station',      'DC Fast (CCS)',      18, 2021, 'Tata Power EV');
CALL ins_cs('Haryana','Gurugram',     'Cyber Hub EV Station',      'AC Slow (Type 2)',   24, 2021, 'Tata Power EV');
CALL ins_cs('Haryana','Gurugram',     'DLF Cyber City EV Hub',     'DC Fast (CCS)',      12, 2022, 'ChargeZone');
CALL ins_cs('Haryana','Faridabad',    'Faridabad EV Zone',         'Bharat AC-001',      20, 2023, 'REIL');

-- =============================================================================
-- SECTION 13 — WEST BENGAL
-- =============================================================================
CALL ins_cs('West Bengal','Kolkata',   'Park Street EV Hub',       'DC Fast (CCS)',      14, 2022, 'ChargeZone');
CALL ins_cs('West Bengal','Kolkata',   'Park Street EV Hub',       'AC Slow (Type 2)',   18, 2022, 'ChargeZone');
CALL ins_cs('West Bengal','Kolkata',   'Salt Lake EV Station',     'DC Fast (CCS)',      10, 2023, 'Tata Power EV');
CALL ins_cs('West Bengal','Howrah',    'Howrah EV Hub',            'Bharat AC-001',      16, 2024, 'REIL');

-- =============================================================================
-- SECTION 14 — MADHYA PRADESH
-- =============================================================================
CALL ins_cs('Madhya Pradesh','Bhopal',  'MP Nagar EV Hub',         'DC Fast (CCS)',      12, 2023, 'ChargeZone');
CALL ins_cs('Madhya Pradesh','Bhopal',  'MP Nagar EV Hub',         'AC Slow (Type 2)',   16, 2023, 'ChargeZone');
CALL ins_cs('Madhya Pradesh','Indore',  'Vijay Nagar EV Station',  'DC Fast (CCS)',      14, 2023, 'Tata Power EV');
CALL ins_cs('Madhya Pradesh','Indore',  'Palasia EV Hub',          'Bharat AC-001',      20, 2024, 'REIL');

-- =============================================================================
-- SECTION 15 — BIHAR
-- =============================================================================
CALL ins_cs('Bihar','Patna',           'Bailey Road EV Hub',       'DC Fast (CCS)',       8, 2023, 'ChargeZone');
CALL ins_cs('Bihar','Patna',           'Bailey Road EV Hub',       'Bharat AC-001',      14, 2023, 'ChargeZone');
CALL ins_cs('Bihar','Gaya',            'Gaya EV Station',          'Bharat AC-001',      10, 2024, 'REIL');

-- =============================================================================
-- SECTION 16 — GOA
-- =============================================================================
CALL ins_cs('Goa','Panaji',            'Panaji EV Hub',            'DC Fast (CCS)',      10, 2023, 'ChargeZone');
CALL ins_cs('Goa','Panaji',            'Panaji EV Hub',            'AC Slow (Type 2)',   14, 2023, 'ChargeZone');
CALL ins_cs('Goa','Margao',            'Margao EV Station',        'Bharat AC-001',      12, 2024, 'REIL');

-- =============================================================================
-- CLEAN UP
-- =============================================================================
DROP PROCEDURE IF EXISTS ins_cs;

-- =============================================================================
-- VERIFY
-- =============================================================================
SELECT
    state,
    COUNT(DISTINCT city)         AS cities_covered,
    COUNT(DISTINCT station_name) AS station_locations,
    SUM(station_count)           AS total_charger_points,
    COUNT(DISTINCT charger_type) AS charger_type_variety
FROM charging_stations
WHERE data_source = 'Sample'
GROUP BY state
ORDER BY total_charger_points DESC;

SELECT
    charger_type,
    COUNT(*)           AS station_entries,
    SUM(station_count) AS total_charger_points
FROM charging_stations
WHERE data_source = 'Sample'
GROUP BY charger_type
ORDER BY total_charger_points DESC;
