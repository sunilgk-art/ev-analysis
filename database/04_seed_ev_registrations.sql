-- =============================================================================
-- FILE: 04_seed_ev_registrations.sql
-- DATABASE: ev_adoption_db  →  TABLE: ev_registrations
--
-- ╔══════════════════════════════════════════════════════════════════════════╗
-- ║  ⚠  THIS IS SAMPLE / ILLUSTRATIVE DATA                                  ║
-- ║                                                                          ║
-- ║  Numbers are illustrative and do NOT represent official government       ║
-- ║  figures. They are designed to exercise the full query surface of the    ║
-- ║  schema (multiple states, years, categories, brands, cities).           ║
-- ║                                                                          ║
-- ║  To replace with real data:                                              ║
-- ║    1. Download VAHAN / MoRTH datasets.                                   ║
-- ║    2. Set data_source = 'VAHAN' and is_verified = 1 in your INSERT/LOAD. ║
-- ║    3. Run: DELETE FROM ev_registrations WHERE data_source = 'Sample';    ║
-- ║       before loading official data to avoid mixing datasets.             ║
-- ╚══════════════════════════════════════════════════════════════════════════╝
--
-- SCHEMA CONTRACT:
--   • state_id is resolved with a subquery on states.state_name.
--   • brand_id is resolved with a subquery on ev_brands.brand_name.
--   • The UNIQUE KEY (state,city,year,category,type,brand) prevents duplicates.
--   • ON DUPLICATE KEY UPDATE recalculates total_registrations on re-import.
--
-- HOW TO IMPORT:
--   mysql -u root -p ev_adoption_db < 04_seed_ev_registrations.sql
-- =============================================================================

USE ev_adoption_db;

-- Helper procedure for a readable INSERT without repeating the subqueries ───
DELIMITER $$
DROP PROCEDURE IF EXISTS ins_ev $$
CREATE PROCEDURE ins_ev(
    p_state      VARCHAR(100),
    p_city       VARCHAR(100),
    p_year       SMALLINT,
    p_category   VARCHAR(30),
    p_type       VARCHAR(10),
    p_brand      VARCHAR(100),
    p_count      INT
)
BEGIN
    INSERT INTO ev_registrations
        (state_id, brand_id, state, city, registration_year,
         vehicle_category, vehicle_type, ev_brand, total_registrations,
         data_source, is_verified)
    VALUES (
        (SELECT id FROM states     WHERE state_name = p_state LIMIT 1),
        (SELECT id FROM ev_brands  WHERE brand_name = p_brand LIMIT 1),
        p_state, p_city, p_year,
        p_category, p_type, p_brand, p_count,
        'Sample', 0
    )
    ON DUPLICATE KEY UPDATE
        total_registrations = VALUES(total_registrations),
        updated_at          = CURRENT_TIMESTAMP;
END $$
DELIMITER ;

-- =============================================================================
-- SECTION A — TWO-WHEELER EV REGISTRATIONS  (2019–2024)
-- Top cities per top state, major brands
-- =============================================================================

-- ── Uttar Pradesh ─────────────────────────────────────────────────────────────
CALL ins_ev('Uttar Pradesh','Lucknow',   2019,'Two-Wheeler','BEV','Hero Electric',    8420);
CALL ins_ev('Uttar Pradesh','Kanpur',    2019,'Two-Wheeler','BEV','Ampere Vehicles',  5120);
CALL ins_ev('Uttar Pradesh','Agra',      2019,'Two-Wheeler','BEV','Okinawa Autotech', 3840);
CALL ins_ev('Uttar Pradesh','Lucknow',   2020,'Two-Wheeler','BEV','Hero Electric',   11800);
CALL ins_ev('Uttar Pradesh','Kanpur',    2020,'Two-Wheeler','BEV','Ampere Vehicles',  7200);
CALL ins_ev('Uttar Pradesh','Varanasi',  2020,'Two-Wheeler','BEV','Okinawa Autotech', 5600);
CALL ins_ev('Uttar Pradesh','Lucknow',   2021,'Two-Wheeler','BEV','Ola Electric',    18400);
CALL ins_ev('Uttar Pradesh','Lucknow',   2021,'Two-Wheeler','BEV','Ather Energy',     9200);
CALL ins_ev('Uttar Pradesh','Kanpur',    2021,'Two-Wheeler','BEV','Hero Electric',   12600);
CALL ins_ev('Uttar Pradesh','Agra',      2021,'Two-Wheeler','BEV','TVS iQube',        7800);
CALL ins_ev('Uttar Pradesh','Lucknow',   2022,'Two-Wheeler','BEV','Ola Electric',    42000);
CALL ins_ev('Uttar Pradesh','Kanpur',    2022,'Two-Wheeler','BEV','Ola Electric',    22000);
CALL ins_ev('Uttar Pradesh','Varanasi',  2022,'Two-Wheeler','BEV','Bajaj Chetak',    16000);
CALL ins_ev('Uttar Pradesh','Agra',      2022,'Two-Wheeler','BEV','TVS iQube',       12000);
CALL ins_ev('Uttar Pradesh','Prayagraj', 2022,'Two-Wheeler','BEV','Hero Electric',    9000);
CALL ins_ev('Uttar Pradesh','Lucknow',   2023,'Two-Wheeler','BEV','Ola Electric',    82000);
CALL ins_ev('Uttar Pradesh','Kanpur',    2023,'Two-Wheeler','BEV','Ola Electric',    44000);
CALL ins_ev('Uttar Pradesh','Varanasi',  2023,'Two-Wheeler','BEV','Bajaj Chetak',    30000);
CALL ins_ev('Uttar Pradesh','Agra',      2023,'Two-Wheeler','BEV','TVS iQube',       22000);
CALL ins_ev('Uttar Pradesh','Noida',     2023,'Two-Wheeler','BEV','Ather Energy',    18000);
CALL ins_ev('Uttar Pradesh','Lucknow',   2024,'Two-Wheeler','BEV','Ola Electric',   155000);
CALL ins_ev('Uttar Pradesh','Kanpur',    2024,'Two-Wheeler','BEV','Ola Electric',    82000);
CALL ins_ev('Uttar Pradesh','Noida',     2024,'Two-Wheeler','BEV','Ather Energy',    58000);
CALL ins_ev('Uttar Pradesh','Varanasi',  2024,'Two-Wheeler','BEV','Bajaj Chetak',    42000);
CALL ins_ev('Uttar Pradesh','Agra',      2024,'Two-Wheeler','BEV','TVS iQube',       34000);
CALL ins_ev('Uttar Pradesh','Prayagraj', 2024,'Two-Wheeler','BEV','Hero Electric',   24000);
CALL ins_ev('Uttar Pradesh','Meerut',    2024,'Two-Wheeler','BEV','Ampere Vehicles', 18000);

-- ── Maharashtra ───────────────────────────────────────────────────────────────
CALL ins_ev('Maharashtra','Pune',       2019,'Two-Wheeler','BEV','Ather Energy',    6200);
CALL ins_ev('Maharashtra','Mumbai',     2019,'Two-Wheeler','BEV','Bajaj Chetak',    4800);
CALL ins_ev('Maharashtra','Nashik',     2019,'Two-Wheeler','BEV','Ampere Vehicles', 2600);
CALL ins_ev('Maharashtra','Pune',       2020,'Two-Wheeler','BEV','Ather Energy',    8800);
CALL ins_ev('Maharashtra','Mumbai',     2020,'Two-Wheeler','BEV','Bajaj Chetak',    6800);
CALL ins_ev('Maharashtra','Nagpur',     2020,'Two-Wheeler','BEV','Hero Electric',   4000);
CALL ins_ev('Maharashtra','Pune',       2021,'Two-Wheeler','BEV','Ola Electric',   16000);
CALL ins_ev('Maharashtra','Mumbai',     2021,'Two-Wheeler','BEV','Ola Electric',   12400);
CALL ins_ev('Maharashtra','Pune',       2021,'Two-Wheeler','BEV','Ather Energy',   10000);
CALL ins_ev('Maharashtra','Nagpur',     2021,'Two-Wheeler','BEV','Bajaj Chetak',    6400);
CALL ins_ev('Maharashtra','Pune',       2022,'Two-Wheeler','BEV','Ola Electric',   36000);
CALL ins_ev('Maharashtra','Mumbai',     2022,'Two-Wheeler','BEV','Ola Electric',   28000);
CALL ins_ev('Maharashtra','Nagpur',     2022,'Two-Wheeler','BEV','Bajaj Chetak',   12000);
CALL ins_ev('Maharashtra','Nashik',     2022,'Two-Wheeler','BEV','TVS iQube',       8000);
CALL ins_ev('Maharashtra','Aurangabad', 2022,'Two-Wheeler','BEV','Ather Energy',    6400);
CALL ins_ev('Maharashtra','Pune',       2023,'Two-Wheeler','BEV','Ola Electric',   64000);
CALL ins_ev('Maharashtra','Mumbai',     2023,'Two-Wheeler','BEV','Ola Electric',   52000);
CALL ins_ev('Maharashtra','Nagpur',     2023,'Two-Wheeler','BEV','Bajaj Chetak',   22000);
CALL ins_ev('Maharashtra','Nashik',     2023,'Two-Wheeler','BEV','TVS iQube',      14000);
CALL ins_ev('Maharashtra','Pune',       2024,'Two-Wheeler','BEV','Ola Electric',  118000);
CALL ins_ev('Maharashtra','Mumbai',     2024,'Two-Wheeler','BEV','Ola Electric',   86000);
CALL ins_ev('Maharashtra','Nagpur',     2024,'Two-Wheeler','BEV','Bajaj Chetak',   34000);
CALL ins_ev('Maharashtra','Nashik',     2024,'Two-Wheeler','BEV','TVS iQube',      22000);
CALL ins_ev('Maharashtra','Pune',       2024,'Two-Wheeler','BEV','Ather Energy',   16000);

-- ── Karnataka ─────────────────────────────────────────────────────────────────
CALL ins_ev('Karnataka','Bengaluru',  2020,'Two-Wheeler','BEV','Ather Energy',    8200);
CALL ins_ev('Karnataka','Bengaluru',  2020,'Two-Wheeler','BEV','Ola Electric',    6400);
CALL ins_ev('Karnataka','Mysuru',     2020,'Two-Wheeler','BEV','Hero Electric',   3200);
CALL ins_ev('Karnataka','Bengaluru',  2021,'Two-Wheeler','BEV','Ola Electric',   16000);
CALL ins_ev('Karnataka','Bengaluru',  2021,'Two-Wheeler','BEV','Ather Energy',   12000);
CALL ins_ev('Karnataka','Hubli',      2021,'Two-Wheeler','BEV','Bajaj Chetak',    4800);
CALL ins_ev('Karnataka','Bengaluru',  2022,'Two-Wheeler','BEV','Ola Electric',   38000);
CALL ins_ev('Karnataka','Bengaluru',  2022,'Two-Wheeler','BEV','Ather Energy',   24000);
CALL ins_ev('Karnataka','Mysuru',     2022,'Two-Wheeler','BEV','TVS iQube',       8000);
CALL ins_ev('Karnataka','Bengaluru',  2023,'Two-Wheeler','BEV','Ola Electric',   74000);
CALL ins_ev('Karnataka','Bengaluru',  2023,'Two-Wheeler','BEV','Ather Energy',   46000);
CALL ins_ev('Karnataka','Mysuru',     2023,'Two-Wheeler','BEV','TVS iQube',      14000);
CALL ins_ev('Karnataka','Bengaluru',  2024,'Two-Wheeler','BEV','Ola Electric',  128000);
CALL ins_ev('Karnataka','Bengaluru',  2024,'Two-Wheeler','BEV','Ather Energy',   74000);
CALL ins_ev('Karnataka','Mysuru',     2024,'Two-Wheeler','BEV','TVS iQube',      22000);
CALL ins_ev('Karnataka','Hubli',      2024,'Two-Wheeler','BEV','Bajaj Chetak',   14000);

-- ── Tamil Nadu ────────────────────────────────────────────────────────────────
CALL ins_ev('Tamil Nadu','Chennai',   2020,'Two-Wheeler','BEV','TVS iQube',      7200);
CALL ins_ev('Tamil Nadu','Coimbatore',2020,'Two-Wheeler','BEV','Ather Energy',   4800);
CALL ins_ev('Tamil Nadu','Chennai',   2021,'Two-Wheeler','BEV','TVS iQube',     14400);
CALL ins_ev('Tamil Nadu','Coimbatore',2021,'Two-Wheeler','BEV','Ola Electric',   8800);
CALL ins_ev('Tamil Nadu','Madurai',   2021,'Two-Wheeler','BEV','Hero Electric',  5200);
CALL ins_ev('Tamil Nadu','Chennai',   2022,'Two-Wheeler','BEV','TVS iQube',     32000);
CALL ins_ev('Tamil Nadu','Coimbatore',2022,'Two-Wheeler','BEV','Ola Electric',  18000);
CALL ins_ev('Tamil Nadu','Salem',     2022,'Two-Wheeler','BEV','Ather Energy',  10000);
CALL ins_ev('Tamil Nadu','Chennai',   2023,'Two-Wheeler','BEV','TVS iQube',     60000);
CALL ins_ev('Tamil Nadu','Coimbatore',2023,'Two-Wheeler','BEV','Ola Electric',  34000);
CALL ins_ev('Tamil Nadu','Madurai',   2023,'Two-Wheeler','BEV','Bajaj Chetak',  16000);
CALL ins_ev('Tamil Nadu','Chennai',   2024,'Two-Wheeler','BEV','TVS iQube',    110000);
CALL ins_ev('Tamil Nadu','Coimbatore',2024,'Two-Wheeler','BEV','Ola Electric',  60000);
CALL ins_ev('Tamil Nadu','Madurai',   2024,'Two-Wheeler','BEV','Bajaj Chetak',  28000);
CALL ins_ev('Tamil Nadu','Salem',     2024,'Two-Wheeler','BEV','Ather Energy',  16000);

-- ── Delhi ─────────────────────────────────────────────────────────────────────
CALL ins_ev('Delhi','New Delhi',     2019,'Two-Wheeler','BEV','Hero Electric',   3400);
CALL ins_ev('Delhi','New Delhi',     2020,'Two-Wheeler','BEV','Hero Electric',   4800);
CALL ins_ev('Delhi','New Delhi',     2021,'Two-Wheeler','BEV','Ola Electric',    8800);
CALL ins_ev('Delhi','South Delhi',   2021,'Two-Wheeler','BEV','Ather Energy',    5600);
CALL ins_ev('Delhi','New Delhi',     2022,'Two-Wheeler','BEV','Ola Electric',   20000);
CALL ins_ev('Delhi','South Delhi',   2022,'Two-Wheeler','BEV','Ather Energy',   12000);
CALL ins_ev('Delhi','West Delhi',    2022,'Two-Wheeler','BEV','Bajaj Chetak',    7200);
CALL ins_ev('Delhi','New Delhi',     2023,'Two-Wheeler','BEV','Ola Electric',   38000);
CALL ins_ev('Delhi','South Delhi',   2023,'Two-Wheeler','BEV','Ather Energy',   22000);
CALL ins_ev('Delhi','East Delhi',    2023,'Two-Wheeler','BEV','TVS iQube',      12000);
CALL ins_ev('Delhi','New Delhi',     2024,'Two-Wheeler','BEV','Ola Electric',   64000);
CALL ins_ev('Delhi','South Delhi',   2024,'Two-Wheeler','BEV','Ather Energy',   38000);
CALL ins_ev('Delhi','West Delhi',    2024,'Two-Wheeler','BEV','Bajaj Chetak',   22000);
CALL ins_ev('Delhi','East Delhi',    2024,'Two-Wheeler','BEV','TVS iQube',      14000);

-- ── Gujarat ───────────────────────────────────────────────────────────────────
CALL ins_ev('Gujarat','Ahmedabad',  2020,'Two-Wheeler','BEV','Ather Energy',   5600);
CALL ins_ev('Gujarat','Surat',      2020,'Two-Wheeler','BEV','Okinawa Autotech',3800);
CALL ins_ev('Gujarat','Ahmedabad',  2021,'Two-Wheeler','BEV','Ola Electric',   12000);
CALL ins_ev('Gujarat','Surat',      2021,'Two-Wheeler','BEV','Ola Electric',    8000);
CALL ins_ev('Gujarat','Vadodara',   2021,'Two-Wheeler','BEV','Ather Energy',    5200);
CALL ins_ev('Gujarat','Ahmedabad',  2022,'Two-Wheeler','BEV','Ola Electric',   28000);
CALL ins_ev('Gujarat','Surat',      2022,'Two-Wheeler','BEV','Ola Electric',   18000);
CALL ins_ev('Gujarat','Rajkot',     2022,'Two-Wheeler','BEV','Bajaj Chetak',   10000);
CALL ins_ev('Gujarat','Ahmedabad',  2023,'Two-Wheeler','BEV','Ola Electric',   52000);
CALL ins_ev('Gujarat','Surat',      2023,'Two-Wheeler','BEV','Ola Electric',   32000);
CALL ins_ev('Gujarat','Ahmedabad',  2024,'Two-Wheeler','BEV','Ola Electric',   86000);
CALL ins_ev('Gujarat','Surat',      2024,'Two-Wheeler','BEV','Ola Electric',   52000);
CALL ins_ev('Gujarat','Vadodara',   2024,'Two-Wheeler','BEV','Ather Energy',   24000);

-- =============================================================================
-- SECTION B — THREE-WHEELER EV REGISTRATIONS  (2020–2024)
-- =============================================================================

CALL ins_ev('Uttar Pradesh','Lucknow',    2020,'Three-Wheeler','BEV','Mahindra Treo',   2800);
CALL ins_ev('Uttar Pradesh','Kanpur',     2020,'Three-Wheeler','BEV','Kinetic Green',   1800);
CALL ins_ev('Uttar Pradesh','Lucknow',    2021,'Three-Wheeler','BEV','Mahindra Treo',   4800);
CALL ins_ev('Uttar Pradesh','Kanpur',     2021,'Three-Wheeler','BEV','Euler Motors',    3200);
CALL ins_ev('Uttar Pradesh','Lucknow',    2022,'Three-Wheeler','BEV','Mahindra Treo',  10000);
CALL ins_ev('Uttar Pradesh','Varanasi',   2022,'Three-Wheeler','BEV','Euler Motors',    6000);
CALL ins_ev('Uttar Pradesh','Lucknow',    2023,'Three-Wheeler','BEV','Mahindra Treo',  18000);
CALL ins_ev('Uttar Pradesh','Kanpur',     2023,'Three-Wheeler','BEV','Euler Motors',   10000);
CALL ins_ev('Uttar Pradesh','Lucknow',    2024,'Three-Wheeler','BEV','Mahindra Treo',  32000);
CALL ins_ev('Uttar Pradesh','Kanpur',     2024,'Three-Wheeler','BEV','Euler Motors',   18000);
CALL ins_ev('Uttar Pradesh','Agra',       2024,'Three-Wheeler','BEV','Kinetic Green',  12000);

CALL ins_ev('Delhi','New Delhi',          2020,'Three-Wheeler','BEV','Mahindra Treo',   2200);
CALL ins_ev('Delhi','New Delhi',          2021,'Three-Wheeler','BEV','Mahindra Treo',   3800);
CALL ins_ev('Delhi','New Delhi',          2022,'Three-Wheeler','BEV','Mahindra Treo',   8000);
CALL ins_ev('Delhi','South Delhi',        2022,'Three-Wheeler','BEV','Euler Motors',    4800);
CALL ins_ev('Delhi','New Delhi',          2023,'Three-Wheeler','BEV','Mahindra Treo',  14000);
CALL ins_ev('Delhi','New Delhi',          2024,'Three-Wheeler','BEV','Mahindra Treo',  24000);
CALL ins_ev('Delhi','South Delhi',        2024,'Three-Wheeler','BEV','Euler Motors',   14000);

CALL ins_ev('Maharashtra','Mumbai',       2021,'Three-Wheeler','BEV','Mahindra Treo',   4200);
CALL ins_ev('Maharashtra','Pune',         2021,'Three-Wheeler','BEV','Piaggio Ape E-City',2800);
CALL ins_ev('Maharashtra','Mumbai',       2022,'Three-Wheeler','BEV','Mahindra Treo',   9600);
CALL ins_ev('Maharashtra','Pune',         2022,'Three-Wheeler','BEV','Piaggio Ape E-City',5600);
CALL ins_ev('Maharashtra','Mumbai',       2023,'Three-Wheeler','BEV','Mahindra Treo',  18000);
CALL ins_ev('Maharashtra','Mumbai',       2024,'Three-Wheeler','BEV','Mahindra Treo',  32000);
CALL ins_ev('Maharashtra','Pune',         2024,'Three-Wheeler','BEV','Piaggio Ape E-City',16000);

CALL ins_ev('Karnataka','Bengaluru',      2021,'Three-Wheeler','BEV','Mahindra Treo',   3200);
CALL ins_ev('Karnataka','Bengaluru',      2022,'Three-Wheeler','BEV','Mahindra Treo',   7200);
CALL ins_ev('Karnataka','Bengaluru',      2023,'Three-Wheeler','BEV','Mahindra Treo',  13000);
CALL ins_ev('Karnataka','Bengaluru',      2024,'Three-Wheeler','BEV','Mahindra Treo',  22000);

-- =============================================================================
-- SECTION C — FOUR-WHEELER EV REGISTRATIONS  (2020–2024)
-- =============================================================================

CALL ins_ev('Maharashtra','Mumbai',      2020,'Four-Wheeler','BEV','MG ZS EV',          1800);
CALL ins_ev('Maharashtra','Pune',        2020,'Four-Wheeler','BEV','Tata Nexon EV',     2400);
CALL ins_ev('Maharashtra','Mumbai',      2021,'Four-Wheeler','BEV','Tata Nexon EV',     4800);
CALL ins_ev('Maharashtra','Pune',        2021,'Four-Wheeler','BEV','MG ZS EV',          2800);
CALL ins_ev('Maharashtra','Mumbai',      2021,'Four-Wheeler','BEV','Hyundai Kona EV',    800);
CALL ins_ev('Maharashtra','Mumbai',      2022,'Four-Wheeler','BEV','Tata Nexon EV',    11200);
CALL ins_ev('Maharashtra','Pune',        2022,'Four-Wheeler','BEV','Tata Tigor EV',     5600);
CALL ins_ev('Maharashtra','Mumbai',      2022,'Four-Wheeler','BEV','MG ZS EV',          3200);
CALL ins_ev('Maharashtra','Nagpur',      2022,'Four-Wheeler','BEV','Tata Nexon EV',     2400);
CALL ins_ev('Maharashtra','Mumbai',      2023,'Four-Wheeler','BEV','Tata Nexon EV',    22000);
CALL ins_ev('Maharashtra','Pune',        2023,'Four-Wheeler','BEV','Tata Nexon EV',    16000);
CALL ins_ev('Maharashtra','Mumbai',      2023,'Four-Wheeler','BEV','Tata Tigor EV',     8000);
CALL ins_ev('Maharashtra','Mumbai',      2024,'Four-Wheeler','BEV','Tata Nexon EV',    40000);
CALL ins_ev('Maharashtra','Pune',        2024,'Four-Wheeler','BEV','Tata Punch EV',    22000);
CALL ins_ev('Maharashtra','Nagpur',      2024,'Four-Wheeler','BEV','Tata Nexon EV',    12000);
CALL ins_ev('Maharashtra','Mumbai',      2024,'Four-Wheeler','BEV','MG ZS EV',          8000);

CALL ins_ev('Karnataka','Bengaluru',     2020,'Four-Wheeler','BEV','Tata Nexon EV',    2000);
CALL ins_ev('Karnataka','Bengaluru',     2020,'Four-Wheeler','BEV','MG ZS EV',         1400);
CALL ins_ev('Karnataka','Bengaluru',     2021,'Four-Wheeler','BEV','Tata Nexon EV',    4400);
CALL ins_ev('Karnataka','Bengaluru',     2022,'Four-Wheeler','BEV','Tata Nexon EV',   10000);
CALL ins_ev('Karnataka','Bengaluru',     2022,'Four-Wheeler','BEV','MG ZS EV',         3800);
CALL ins_ev('Karnataka','Bengaluru',     2022,'Four-Wheeler','PHEV','Hyundai Ioniq 5',  600);
CALL ins_ev('Karnataka','Bengaluru',     2023,'Four-Wheeler','BEV','Tata Nexon EV',   20000);
CALL ins_ev('Karnataka','Bengaluru',     2023,'Four-Wheeler','BEV','Tata Punch EV',    8000);
CALL ins_ev('Karnataka','Bengaluru',     2024,'Four-Wheeler','BEV','Tata Nexon EV',   36000);
CALL ins_ev('Karnataka','Bengaluru',     2024,'Four-Wheeler','BEV','Tata Punch EV',   18000);
CALL ins_ev('Karnataka','Mysuru',        2024,'Four-Wheeler','BEV','Tata Nexon EV',   10000);

CALL ins_ev('Delhi','New Delhi',         2020,'Four-Wheeler','BEV','Tata Nexon EV',    1600);
CALL ins_ev('Delhi','New Delhi',         2021,'Four-Wheeler','BEV','Tata Nexon EV',    3400);
CALL ins_ev('Delhi','New Delhi',         2022,'Four-Wheeler','BEV','Tata Nexon EV',    8000);
CALL ins_ev('Delhi','South Delhi',       2022,'Four-Wheeler','BEV','MG ZS EV',         3200);
CALL ins_ev('Delhi','New Delhi',         2022,'Four-Wheeler','PHEV','BMW iX',           400);
CALL ins_ev('Delhi','New Delhi',         2023,'Four-Wheeler','BEV','Tata Nexon EV',   16000);
CALL ins_ev('Delhi','South Delhi',       2023,'Four-Wheeler','BEV','Tata Punch EV',    6400);
CALL ins_ev('Delhi','New Delhi',         2024,'Four-Wheeler','BEV','Tata Nexon EV',   28000);
CALL ins_ev('Delhi','South Delhi',       2024,'Four-Wheeler','BEV','Tata Punch EV',   14000);
CALL ins_ev('Delhi','New Delhi',         2024,'Four-Wheeler','PHEV','BMW iX',          1200);
CALL ins_ev('Delhi','New Delhi',         2024,'Four-Wheeler','BEV','BYD Atto 3',       2800);

-- ── Rajasthan ─────────────────────────────────────────────────────────────────
CALL ins_ev('Rajasthan','Jaipur',       2021,'Two-Wheeler','BEV','Ola Electric',    8800);
CALL ins_ev('Rajasthan','Jaipur',       2021,'Two-Wheeler','BEV','Hero Electric',   5200);
CALL ins_ev('Rajasthan','Jaipur',       2022,'Two-Wheeler','BEV','Ola Electric',   22000);
CALL ins_ev('Rajasthan','Jaipur',       2022,'Two-Wheeler','BEV','Bajaj Chetak',   12000);
CALL ins_ev('Rajasthan','Jodhpur',      2022,'Two-Wheeler','BEV','Hero Electric',   7200);
CALL ins_ev('Rajasthan','Jaipur',       2023,'Two-Wheeler','BEV','Ola Electric',   44000);
CALL ins_ev('Rajasthan','Jaipur',       2023,'Two-Wheeler','BEV','Bajaj Chetak',   24000);
CALL ins_ev('Rajasthan','Jaipur',       2024,'Two-Wheeler','BEV','Ola Electric',   84000);
CALL ins_ev('Rajasthan','Jaipur',       2024,'Two-Wheeler','BEV','Bajaj Chetak',   44000);
CALL ins_ev('Rajasthan','Jaipur',       2024,'Four-Wheeler','BEV','Tata Nexon EV', 10400);
CALL ins_ev('Rajasthan','Jodhpur',      2024,'Two-Wheeler','BEV','TVS iQube',      28000);
CALL ins_ev('Rajasthan','Udaipur',      2024,'Two-Wheeler','BEV','Ola Electric',   16000);

-- ── Kerala ────────────────────────────────────────────────────────────────────
CALL ins_ev('Kerala','Thiruvananthapuram',2021,'Two-Wheeler','BEV','Ather Energy',  4800);
CALL ins_ev('Kerala','Kochi',            2021,'Two-Wheeler','BEV','Ola Electric',   6400);
CALL ins_ev('Kerala','Kozhikode',        2021,'Two-Wheeler','BEV','TVS iQube',      4000);
CALL ins_ev('Kerala','Kochi',            2022,'Two-Wheeler','BEV','Ola Electric',  14000);
CALL ins_ev('Kerala','Thiruvananthapuram',2022,'Two-Wheeler','BEV','Ather Energy', 10000);
CALL ins_ev('Kerala','Kochi',            2022,'Four-Wheeler','BEV','Tata Nexon EV', 2800);
CALL ins_ev('Kerala','Kochi',            2023,'Two-Wheeler','BEV','Ola Electric',  26000);
CALL ins_ev('Kerala','Kochi',            2023,'Four-Wheeler','BEV','Tata Nexon EV', 5600);
CALL ins_ev('Kerala','Kochi',            2024,'Two-Wheeler','BEV','Ola Electric',  48000);
CALL ins_ev('Kerala','Kochi',            2024,'Four-Wheeler','BEV','Tata Nexon EV',10400);
CALL ins_ev('Kerala','Thiruvananthapuram',2024,'Two-Wheeler','BEV','Ather Energy', 22000);
CALL ins_ev('Kerala','Kochi',            2024,'Four-Wheeler','BEV','MG ZS EV',      4000);

-- ── Telangana ─────────────────────────────────────────────────────────────────
CALL ins_ev('Telangana','Hyderabad',    2021,'Two-Wheeler','BEV','Ola Electric',   8000);
CALL ins_ev('Telangana','Hyderabad',    2021,'Two-Wheeler','BEV','Ather Energy',   5200);
CALL ins_ev('Telangana','Hyderabad',    2022,'Two-Wheeler','BEV','Ola Electric',  18000);
CALL ins_ev('Telangana','Hyderabad',    2022,'Two-Wheeler','BEV','Ather Energy',  10000);
CALL ins_ev('Telangana','Hyderabad',    2022,'Four-Wheeler','BEV','Tata Nexon EV', 2800);
CALL ins_ev('Telangana','Hyderabad',    2023,'Two-Wheeler','BEV','Ola Electric',  34000);
CALL ins_ev('Telangana','Hyderabad',    2023,'Four-Wheeler','BEV','Tata Nexon EV', 5600);
CALL ins_ev('Telangana','Hyderabad',    2024,'Two-Wheeler','BEV','Ola Electric',  62000);
CALL ins_ev('Telangana','Hyderabad',    2024,'Four-Wheeler','BEV','Tata Nexon EV',11200);
CALL ins_ev('Telangana','Warangal',     2024,'Two-Wheeler','BEV','Bajaj Chetak',  14000);

-- ── Andhra Pradesh ────────────────────────────────────────────────────────────
CALL ins_ev('Andhra Pradesh','Visakhapatnam',2021,'Two-Wheeler','BEV','Ola Electric',5600);
CALL ins_ev('Andhra Pradesh','Vijayawada',   2021,'Two-Wheeler','BEV','TVS iQube',   4000);
CALL ins_ev('Andhra Pradesh','Visakhapatnam',2022,'Two-Wheeler','BEV','Ola Electric',12000);
CALL ins_ev('Andhra Pradesh','Vijayawada',   2022,'Two-Wheeler','BEV','TVS iQube',    8000);
CALL ins_ev('Andhra Pradesh','Visakhapatnam',2023,'Two-Wheeler','BEV','Ola Electric',24000);
CALL ins_ev('Andhra Pradesh','Vijayawada',   2023,'Two-Wheeler','BEV','Bajaj Chetak',14000);
CALL ins_ev('Andhra Pradesh','Visakhapatnam',2024,'Two-Wheeler','BEV','Ola Electric',44000);
CALL ins_ev('Andhra Pradesh','Vijayawada',   2024,'Two-Wheeler','BEV','Bajaj Chetak',26000);
CALL ins_ev('Andhra Pradesh','Tirupati',     2024,'Two-Wheeler','BEV','TVS iQube',   16000);

-- ── Bihar ─────────────────────────────────────────────────────────────────────
CALL ins_ev('Bihar','Patna',          2021,'Two-Wheeler','BEV','Hero Electric',   4800);
CALL ins_ev('Bihar','Patna',          2022,'Two-Wheeler','BEV','Hero Electric',   9600);
CALL ins_ev('Bihar','Gaya',           2022,'Two-Wheeler','BEV','Ampere Vehicles', 4800);
CALL ins_ev('Bihar','Patna',          2023,'Two-Wheeler','BEV','Hero Electric',  18000);
CALL ins_ev('Bihar','Patna',          2023,'Two-Wheeler','BEV','Ola Electric',   12000);
CALL ins_ev('Bihar','Patna',          2024,'Two-Wheeler','BEV','Hero Electric',  34000);
CALL ins_ev('Bihar','Patna',          2024,'Two-Wheeler','BEV','Ola Electric',   24000);
CALL ins_ev('Bihar','Muzaffarpur',    2024,'Two-Wheeler','BEV','Ampere Vehicles',16000);

-- =============================================================================
-- SECTION D — BUS / HEAVY EV REGISTRATIONS  (2021–2024)
-- =============================================================================

CALL ins_ev('Maharashtra','Mumbai',     2021,'Bus','BEV','Olectra Greentech',   48);
CALL ins_ev('Maharashtra','Pune',       2021,'Bus','BEV','Tata Motors (Bus)',   36);
CALL ins_ev('Maharashtra','Mumbai',     2022,'Bus','BEV','Olectra Greentech',  120);
CALL ins_ev('Maharashtra','Nagpur',     2022,'Bus','BEV','Tata Motors (Bus)',   80);
CALL ins_ev('Maharashtra','Mumbai',     2023,'Bus','BEV','Olectra Greentech',  280);
CALL ins_ev('Maharashtra','Pune',       2023,'Bus','BEV','Tata Motors (Bus)',  180);
CALL ins_ev('Maharashtra','Mumbai',     2024,'Bus','BEV','Olectra Greentech',  600);
CALL ins_ev('Maharashtra','Pune',       2024,'Bus','BEV','Tata Motors (Bus)',  380);

CALL ins_ev('Delhi','New Delhi',        2021,'Bus','BEV','Tata Motors (Bus)',   160);
CALL ins_ev('Delhi','New Delhi',        2022,'Bus','BEV','Tata Motors (Bus)',   400);
CALL ins_ev('Delhi','New Delhi',        2022,'Bus','BEV','Olectra Greentech',  200);
CALL ins_ev('Delhi','New Delhi',        2023,'Bus','BEV','Tata Motors (Bus)',   800);
CALL ins_ev('Delhi','New Delhi',        2023,'Bus','BEV','Olectra Greentech',  480);
CALL ins_ev('Delhi','New Delhi',        2024,'Bus','BEV','Tata Motors (Bus)',  1600);
CALL ins_ev('Delhi','New Delhi',        2024,'Bus','BEV','Olectra Greentech',   900);
CALL ins_ev('Delhi','New Delhi',        2024,'Bus','BEV','JBM Auto',            600);

CALL ins_ev('Karnataka','Bengaluru',    2021,'Bus','BEV','Olectra Greentech',   80);
CALL ins_ev('Karnataka','Bengaluru',    2022,'Bus','BEV','Olectra Greentech',  200);
CALL ins_ev('Karnataka','Bengaluru',    2023,'Bus','BEV','Olectra Greentech',  480);
CALL ins_ev('Karnataka','Bengaluru',    2024,'Bus','BEV','Olectra Greentech', 1000);
CALL ins_ev('Karnataka','Bengaluru',    2024,'Bus','BEV','Tata Motors (Bus)',   600);

CALL ins_ev('Telangana','Hyderabad',    2022,'Bus','BEV','Olectra Greentech',   120);
CALL ins_ev('Telangana','Hyderabad',    2023,'Bus','BEV','Olectra Greentech',   280);
CALL ins_ev('Telangana','Hyderabad',    2024,'Bus','BEV','Olectra Greentech',   600);

CALL ins_ev('Uttar Pradesh','Lucknow',  2022,'Bus','BEV','Tata Motors (Bus)',   160);
CALL ins_ev('Uttar Pradesh','Kanpur',   2022,'Bus','BEV','JBM Auto',             80);
CALL ins_ev('Uttar Pradesh','Lucknow',  2023,'Bus','BEV','Tata Motors (Bus)',   360);
CALL ins_ev('Uttar Pradesh','Lucknow',  2024,'Bus','BEV','Tata Motors (Bus)',   800);
CALL ins_ev('Uttar Pradesh','Noida',    2024,'Bus','BEV','JBM Auto',            480);

-- =============================================================================
-- DROP helper procedure (not needed after seeding)
-- =============================================================================
DROP PROCEDURE IF EXISTS ins_ev;

-- =============================================================================
-- VERIFY
-- =============================================================================
SELECT
    vehicle_category,
    COUNT(DISTINCT CONCAT(state,city))  AS city_state_combos,
    COUNT(*)                            AS rows_inserted,
    SUM(total_registrations)            AS total_ev_count
FROM ev_registrations
WHERE data_source = 'Sample'
GROUP BY vehicle_category
ORDER BY total_ev_count DESC;

SELECT
    registration_year          AS `year`,
    SUM(total_registrations)   AS total_ev
FROM ev_registrations
WHERE data_source = 'Sample'
GROUP BY registration_year
ORDER BY registration_year;
