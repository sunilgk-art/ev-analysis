-- =============================================================
-- schema.sql — MySQL Database Schema + Seed Data
-- EV Adoption Analysis System
--
-- Usage:
--   mysql -u root -p < schema.sql
-- =============================================================

-- ── Create & select database ───────────────────────────────
CREATE DATABASE IF NOT EXISTS ev_analysis_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE ev_analysis_db;

-- =============================================================
-- TABLE 1: ev_registrations
-- One row per (state, year) with vehicle-category breakdowns.
-- =============================================================
CREATE TABLE IF NOT EXISTS ev_registrations (
    id              INT           NOT NULL AUTO_INCREMENT,
    state           VARCHAR(100)  NOT NULL,
    year            SMALLINT      NOT NULL,
    total_ev        INT           NOT NULL DEFAULT 0,
    two_wheeler     INT           NOT NULL DEFAULT 0,
    three_wheeler   INT           NOT NULL DEFAULT 0,
    four_wheeler    INT           NOT NULL DEFAULT 0,
    bus_heavy       INT           NOT NULL DEFAULT 0,
    created_at      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
                                            ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE  KEY uq_state_year (state, year),
    INDEX   ix_state  (state),
    INDEX   ix_year   (year)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =============================================================
-- TABLE 2: charging_stations
-- One row per (state, charger_type, year).
-- =============================================================
CREATE TABLE IF NOT EXISTS charging_stations (
    id              INT           NOT NULL AUTO_INCREMENT,
    state           VARCHAR(100)  NOT NULL,
    charger_type    VARCHAR(100)  NOT NULL,
    station_count   INT           NOT NULL DEFAULT 0,
    year            SMALLINT      NOT NULL,
    created_at      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
                                            ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    INDEX   ix_cs_state  (state),
    INDEX   ix_cs_year   (year),
    INDEX   ix_cs_type   (charger_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =============================================================
-- SEED DATA — ev_registrations
-- 28 Indian states × 6 years (2019–2024)
-- total_ev = two_wheeler + three_wheeler + four_wheeler + bus_heavy
-- =============================================================

-- Uttar Pradesh
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Uttar Pradesh',2019, 42150, 34563, 5399,  1935,  253),
('Uttar Pradesh',2020, 58620, 48069, 7503,  2691,  357),
('Uttar Pradesh',2021, 89730, 73579,11486,  4117,  548),
('Uttar Pradesh',2022,154890,127010,19826,  7108,  946),
('Uttar Pradesh',2023,284650,233413,36435, 13060, 1742),
('Uttar Pradesh',2024,621540,509663,79557, 28510, 3810)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Maharashtra
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Maharashtra',2019, 29800, 19370, 3815,  5964,  651),
('Maharashtra',2020, 41720, 27118, 5340,  8344,  918),
('Maharashtra',2021, 63480, 41262, 8125, 12696, 1397),
('Maharashtra',2022,115740, 75231,14816, 23148, 2545),
('Maharashtra',2023,228360,148434,29230, 45672, 5024),
('Maharashtra',2024,438920,285298,56182, 87784, 9656)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Karnataka
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Karnataka',2019, 21240, 15293, 2718,  2548,  681),
('Karnataka',2020, 29760, 21427, 3807,  3568,  958),
('Karnataka',2021, 45360, 32659, 5806,  5443, 1452),
('Karnataka',2022, 83640, 60221,10706, 10037, 2676),
('Karnataka',2023,163480,117705,20925, 19618, 5232),
('Karnataka',2024,312780,225202,40036, 37534,10008)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Tamil Nadu
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Tamil Nadu',2019, 20120, 15694, 2576,  1510,  340),
('Tamil Nadu',2020, 28170, 21973, 3606,  2113,  478),
('Tamil Nadu',2021, 42960, 33509, 5499,  3222,  730),
('Tamil Nadu',2022, 79480, 61994,10173,  5961, 1352),
('Tamil Nadu',2023,154820,120760,19817, 11612, 2631),
('Tamil Nadu',2024,295640,230599,37842, 22173, 5026)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Rajasthan
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Rajasthan',2019, 18240, 15504, 2335,   318,   83),
('Rajasthan',2020, 25540, 21709, 3269,   446,  116),
('Rajasthan',2021, 38960, 33116, 4987,   680,  177),
('Rajasthan',2022, 72480, 61608, 9277,  1264,  331),
('Rajasthan',2023,141230,120046,18078,  2461,  645),
('Rajasthan',2024,268450,228183,34362,  4676, 1229)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Gujarat
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Gujarat',2019, 16420, 11168, 2101,  2659,  492),
('Gujarat',2020, 22990, 15633, 2942,  3723,  692),
('Gujarat',2021, 35060, 23841, 4488,  5680, 1051),
('Gujarat',2022, 65320, 44418, 8361, 10582, 1959),
('Gujarat',2023,127680, 86822,16343, 20683, 3832),
('Gujarat',2024,241380,164139,30897, 39101, 7243)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Delhi
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Delhi',2019, 12760,  7021, 1633,  3315,  791),
('Delhi',2020, 17870,  9829, 2287,  4641, 1113),
('Delhi',2021, 27240, 14982, 3487,  7074, 1697),
('Delhi',2022, 51680, 28424, 6615, 13429, 3212),
('Delhi',2023,101180, 55649,12951, 26285, 6295),
('Delhi',2024,187620,103191,24015, 48756,11658)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Madhya Pradesh
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Madhya Pradesh',2019, 11040,  8832, 1413,   662,  133),
('Madhya Pradesh',2020, 15460, 12368, 1979,   927,  186),
('Madhya Pradesh',2021, 23580, 18864, 3018,  1414,  284),
('Madhya Pradesh',2022, 44380, 35504, 5680,  2663,  533),
('Madhya Pradesh',2023, 87480, 69984,11200,  5249, 1047),
('Madhya Pradesh',2024,162480,129984,20797,  9749, 1950)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Andhra Pradesh
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Andhra Pradesh',2019, 10580,  8030, 1354,   956,  240),
('Andhra Pradesh',2020, 14810, 11255, 1896,  1338,  321),
('Andhra Pradesh',2021, 22600, 17176, 2893,  2041,  490),
('Andhra Pradesh',2022, 42640, 32406, 5458,  3851,  925),
('Andhra Pradesh',2023, 83460, 63430,10683,  7536, 1811),
('Andhra Pradesh',2024,155730,118355,19933, 14067, 3375)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Kerala
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Kerala',2019,  9140,  5484, 1170,  2102,  384),
('Kerala',2020, 12800,  7680, 1638,  2944,  538),
('Kerala',2021, 19520, 11712, 2498,  4490,  820),
('Kerala',2022, 37240, 22344, 4769,  8565, 1562),
('Kerala',2023, 72960, 43776, 9339, 16781, 3064),
('Kerala',2024,134920, 80952,17270, 31026, 5672)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Telangana
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Telangana',2019,  8290,  5803, 1062,  1161,  264),
('Telangana',2020, 11610,  8127, 1486,  1625,  372),
('Telangana',2021, 17710, 12397, 2267,  2479,  567),
('Telangana',2022, 33720, 23604, 4316,  4721, 1079),
('Telangana',2023, 65970, 46179, 8445,  9236, 2110),
('Telangana',2024,121840, 85288,15596, 17058, 3898)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Bihar
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Bihar',2019,  6720,  5914,  806,    0,    0),
('Bihar',2020,  9410,  8285, 1125,    0,    0),
('Bihar',2021, 14360, 12637, 1723,    0,    0),
('Bihar',2022, 27480, 24182, 3298,    0,    0),
('Bihar',2023, 53760, 47309, 6451,    0,    0),
('Bihar',2024, 98720, 86874,11846,    0,    0)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- West Bengal
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('West Bengal',2019,  6080,  4438,  779,   669,  194),
('West Bengal',2020,  8512,  6214, 1090,   937,  271),
('West Bengal',2021, 12980,  9475, 1662,  1428,  415),
('West Bengal',2022, 24760, 18075, 3169,  2724,  792),
('West Bengal',2023, 48440, 35361, 6200,  5327, 1552),
('West Bengal',2024, 89340, 65218,11435,  9821, 2866)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Punjab
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Punjab',2019,  5230,  3870,  670,   575,  115),
('Punjab',2020,  7320,  5417,  938,   804,  161),
('Punjab',2021, 11160,  8258, 1429,  1227,  246),
('Punjab',2022, 21240, 15718, 2719,  2336,  467),
('Punjab',2023, 41560, 30755, 5320,  4572,  913),
('Punjab',2024, 76820, 56847, 9833,  8450, 1690)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Haryana
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Haryana',2019,  4930,  3501,  631,   652,  146),
('Haryana',2020,  6900,  4899,  883,   912,  206),
('Haryana',2021, 10520,  7469, 1347,  1391,  313),
('Haryana',2022, 20080, 14257, 2570,  2651,  602),
('Haryana',2023, 39280, 27889, 5028,  5188, 1175),
('Haryana',2024, 72540, 51503, 9285,  9579, 2173)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Odisha
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Odisha',2019,  3690,  3027,  472,   136,   55),
('Odisha',2020,  5170,  4239,  661,   191,   79),
('Odisha',2021,  7880,  6462, 1008,   291,  119),
('Odisha',2022, 15040, 12333, 1925,   554,  228),
('Odisha',2023, 29420, 24124, 3766,  1083,  447),
('Odisha',2024, 54320, 44542, 6953,  2000,  825)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);

-- Remaining states (abbreviated — same pattern)
INSERT INTO ev_registrations (state,year,total_ev,two_wheeler,three_wheeler,four_wheeler,bus_heavy) VALUES
('Jharkhand',      2019, 2940, 2469,  376,   77, 18),
('Jharkhand',      2020, 4120, 3461,  527,  109, 23),
('Jharkhand',      2021, 6280, 5275,  804,  165, 36),
('Jharkhand',      2022,11960,10046, 1531,  314, 69),
('Jharkhand',      2023,23400,19656, 2995,  614,135),
('Jharkhand',      2024,43180,36271, 5527, 1133,249),
('Assam',          2019, 2630, 2264,  337,    0, 29),
('Assam',          2020, 3680, 3165,  471,    0, 44),
('Assam',          2021, 5610, 4825,  718,    0, 67),
('Assam',          2022,10700, 9202, 1370,    0,128),
('Assam',          2023,20940,18009, 2681,    0,250),
('Assam',          2024,38640,33230, 4949,    0,461),
('Himachal Pradesh',2019, 1640, 1115,  210,  278, 37),
('Himachal Pradesh',2020, 2300, 1564,  294,  390, 52),
('Himachal Pradesh',2021, 3500, 2380,  448,  595, 77),
('Himachal Pradesh',2022, 6680, 4542,  855, 1136,147),
('Himachal Pradesh',2023,13080, 8894, 1674, 2223,289),
('Himachal Pradesh',2024,24180,16442, 3095, 4111,532),
('Uttarakhand',    2019, 1350,  972,  173,  176, 29),
('Uttarakhand',    2020, 1890, 1361,  242,  246, 41),
('Uttarakhand',    2021, 2880, 2074,  369,  375, 62),
('Uttarakhand',    2022, 5490, 3953,  703,  715,119),
('Uttarakhand',    2023,10740, 7733, 1375, 1398,234),
('Uttarakhand',    2024,19840,14285, 2540, 2581,434),
('Chhattisgarh',   2019, 1200, 996,  154,   33, 17),
('Chhattisgarh',   2020, 1680, 1394,  215,   46, 25),
('Chhattisgarh',   2021, 2560, 2125,  328,   71, 36),
('Chhattisgarh',   2022, 4880, 4050,  625,  135, 70),
('Chhattisgarh',   2023, 9550, 7927, 1223,  265,135),
('Chhattisgarh',   2024,17620,14625, 2256,  490,249),
('Goa',            2019,  872,  506,  112,  212, 42),
('Goa',            2020, 1221,  708,  157,  297, 59),
('Goa',            2021, 1861, 1079,  239,  452, 91),
('Goa',            2022, 3548, 2058,  455,  862,173),
('Goa',            2023, 6943, 4027,  890, 1687,339),
('Goa',            2024,12840, 7447, 1644, 3118,631),
('Manipur',        2019,  572,  515,   57,    0,  0),
('Manipur',        2020,  801,  721,   80,    0,  0),
('Manipur',        2021, 1221, 1099,  122,    0,  0),
('Manipur',        2022, 2328, 2095,  233,    0,  0),
('Manipur',        2023, 4557, 4101,  456,    0,  0),
('Manipur',        2024, 8420, 7578,  842,    0,  0),
('Meghalaya',      2019,  488,  424,   64,    0,  0),
('Meghalaya',      2020,  683,  594,   89,    0,  0),
('Meghalaya',      2021, 1042,  906,  136,    0,  0),
('Meghalaya',      2022, 1986, 1727,  259,    0,  0),
('Meghalaya',      2023, 3885, 3380,  505,    0,  0),
('Meghalaya',      2024, 7180, 6247,  933,    0,  0),
('Tripura',        2019,  383,  349,   34,    0,  0),
('Tripura',        2020,  537,  489,   48,    0,  0),
('Tripura',        2021,  818,  745,   73,    0,  0),
('Tripura',        2022, 1560, 1421,  139,    0,  0),
('Tripura',        2023, 3053, 2781,  272,    0,  0),
('Tripura',        2024, 5640, 5133,  507,    0,  0),
('Sikkim',         2019,  202,  131,   26,   38,  7),
('Sikkim',         2020,  283,  184,   36,   54, 10),
('Sikkim',         2021,  432,  281,   55,   82, 14),
('Sikkim',         2022,  823,  535,  105,  156, 27),
('Sikkim',         2023, 1611, 1047,  206,  305, 53),
('Sikkim',         2024, 2980, 1935,  381,  564, 100),
('Nagaland',       2019,  159,  141,   18,    0,  0),
('Nagaland',       2020,  222,  198,   24,    0,  0),
('Nagaland',       2021,  339,  302,   37,    0,  0),
('Nagaland',       2022,  647,  576,   71,    0,  0),
('Nagaland',       2023, 1266, 1127,  139,    0,  0),
('Nagaland',       2024, 2340, 2082,  258,    0,  0),
('Arunachal Pradesh',2019, 124,  109,   15,    0,  0),
('Arunachal Pradesh',2020,  173, 152,   21,    0,  0),
('Arunachal Pradesh',2021,  264, 233,   31,    0,  0),
('Arunachal Pradesh',2022,  504, 443,   61,    0,  0),
('Arunachal Pradesh',2023,  985, 868,  117,    0,  0),
('Arunachal Pradesh',2024, 1820,1602,  218,    0,  0)
ON DUPLICATE KEY UPDATE
  total_ev=VALUES(total_ev), two_wheeler=VALUES(two_wheeler),
  three_wheeler=VALUES(three_wheeler), four_wheeler=VALUES(four_wheeler),
  bus_heavy=VALUES(bus_heavy);


-- =============================================================
-- SEED DATA — charging_stations
-- (state, charger_type, year, count)
-- =============================================================
INSERT INTO charging_stations (state, charger_type, year, station_count) VALUES
('Maharashtra',    'AC Slow (Type 2)',   2024,  798),
('Maharashtra',    'DC Fast (CCS)',      2024,  620),
('Maharashtra',    'DC CHAdeMO',         2024,  182),
('Maharashtra',    'Bharat AC-001',      2024,  176),
('Maharashtra',    'Bharat DC-001',      2024,   66),
('Delhi',          'AC Slow (Type 2)',   2024,  701),
('Delhi',          'DC Fast (CCS)',      2024,  540),
('Delhi',          'DC CHAdeMO',         2024,  158),
('Delhi',          'Bharat AC-001',      2024,  150),
('Delhi',          'Bharat DC-001',      2024,   71),
('Karnataka',      'AC Slow (Type 2)',   2024,  580),
('Karnataka',      'DC Fast (CCS)',      2024,  440),
('Karnataka',      'DC CHAdeMO',         2024,  128),
('Karnataka',      'Bharat AC-001',      2024,  130),
('Karnataka',      'Bharat DC-001',      2024,   62),
('Tamil Nadu',     'AC Slow (Type 2)',   2024,  511),
('Tamil Nadu',     'DC Fast (CCS)',      2024,  388),
('Tamil Nadu',     'DC CHAdeMO',         2024,  114),
('Tamil Nadu',     'Bharat AC-001',      2024,  115),
('Tamil Nadu',     'Bharat DC-001',      2024,   52),
('Gujarat',        'AC Slow (Type 2)',   2024,  459),
('Gujarat',        'DC Fast (CCS)',      2024,  348),
('Gujarat',        'DC CHAdeMO',         2024,  102),
('Gujarat',        'Bharat AC-001',      2024,  104),
('Gujarat',        'Bharat DC-001',      2024,   47),
('Telangana',      'AC Slow (Type 2)',   2024,  386),
('Telangana',      'DC Fast (CCS)',      2024,  293),
('Telangana',      'DC CHAdeMO',         2024,   86),
('Telangana',      'Bharat AC-001',      2024,   88),
('Telangana',      'Bharat DC-001',      2024,   39),
('Uttar Pradesh',  'AC Slow (Type 2)',   2024,  364),
('Uttar Pradesh',  'DC Fast (CCS)',      2024,  276),
('Uttar Pradesh',  'DC CHAdeMO',         2024,   81),
('Uttar Pradesh',  'Bharat AC-001',      2024,   82),
('Uttar Pradesh',  'Bharat DC-001',      2024,   37),
('Rajasthan',      'AC Slow (Type 2)',   2024,  314),
('Rajasthan',      'DC Fast (CCS)',      2024,  238),
('Rajasthan',      'DC CHAdeMO',         2024,   70),
('Rajasthan',      'Bharat AC-001',      2024,   70),
('Rajasthan',      'Bharat DC-001',      2024,   32),
('Kerala',         'AC Slow (Type 2)',   2024,  295),
('Kerala',         'DC Fast (CCS)',      2024,  224),
('Kerala',         'DC CHAdeMO',         2024,   66),
('Kerala',         'Bharat AC-001',      2024,   66),
('Kerala',         'Bharat DC-001',      2024,   31),
('Andhra Pradesh', 'AC Slow (Type 2)',   2024,  266),
('Andhra Pradesh', 'DC Fast (CCS)',      2024,  202),
('Andhra Pradesh', 'DC CHAdeMO',         2024,   59),
('Andhra Pradesh', 'Bharat AC-001',      2024,   60),
('Andhra Pradesh', 'Bharat DC-001',      2024,   27),
('Punjab',         'AC Slow (Type 2)',   2024,  210),
('Punjab',         'DC Fast (CCS)',      2024,  159),
('Punjab',         'DC CHAdeMO',         2024,   47),
('Punjab',         'Bharat AC-001',      2024,   47),
('Punjab',         'Bharat DC-001',      2024,   23),
('Haryana',        'AC Slow (Type 2)',   2024,  200),
('Haryana',        'DC Fast (CCS)',      2024,  151),
('Haryana',        'DC CHAdeMO',         2024,   45),
('Haryana',        'Bharat AC-001',      2024,   44),
('Haryana',        'Bharat DC-001',      2024,   22),
('West Bengal',    'AC Slow (Type 2)',   2024,  185),
('West Bengal',    'DC Fast (CCS)',      2024,  141),
('West Bengal',    'DC CHAdeMO',         2024,   41),
('West Bengal',    'Bharat AC-001',      2024,   41),
('West Bengal',    'Bharat DC-001',      2024,   20),
('Madhya Pradesh', 'AC Slow (Type 2)',   2024,  170),
('Madhya Pradesh', 'DC Fast (CCS)',      2024,  129),
('Madhya Pradesh', 'DC CHAdeMO',         2024,   38),
('Madhya Pradesh', 'Bharat AC-001',      2024,   38),
('Madhya Pradesh', 'Bharat DC-001',      2024,   17),
('Bihar',          'AC Slow (Type 2)',   2024,  123),
('Bihar',          'DC Fast (CCS)',      2024,   93),
('Bihar',          'DC CHAdeMO',         2024,   28),
('Bihar',          'Bharat AC-001',      2024,   27),
('Bihar',          'Bharat DC-001',      2024,   13),
('Odisha',         'AC Slow (Type 2)',   2024,   95),
('Odisha',         'DC Fast (CCS)',      2024,   72),
('Odisha',         'DC CHAdeMO',         2024,   21),
('Odisha',         'Bharat AC-001',      2024,   21),
('Odisha',         'Bharat DC-001',      2024,    9),
('Jharkhand',      'AC Slow (Type 2)',   2024,   75),
('Jharkhand',      'DC Fast (CCS)',      2024,   57),
('Jharkhand',      'DC CHAdeMO',         2024,   17),
('Jharkhand',      'Bharat AC-001',      2024,   17),
('Jharkhand',      'Bharat DC-001',      2024,    8),
('Assam',          'AC Slow (Type 2)',   2024,   64),
('Assam',          'DC Fast (CCS)',      2024,   49),
('Assam',          'DC CHAdeMO',         2024,   14),
('Assam',          'Bharat AC-001',      2024,   14),
('Assam',          'Bharat DC-001',      2024,    7),
('Goa',            'AC Slow (Type 2)',   2024,   61),
('Goa',            'DC Fast (CCS)',      2024,   47),
('Goa',            'DC CHAdeMO',         2024,   14),
('Goa',            'Bharat AC-001',      2024,   13),
('Goa',            'Bharat DC-001',      2024,    7),
('Himachal Pradesh','AC Slow (Type 2)',  2024,   42),
('Himachal Pradesh','DC Fast (CCS)',     2024,   32),
('Himachal Pradesh','DC CHAdeMO',        2024,   10),
('Himachal Pradesh','Bharat AC-001',     2024,    9),
('Himachal Pradesh','Bharat DC-001',     2024,    5),
('Uttarakhand',    'AC Slow (Type 2)',   2024,   37),
('Uttarakhand',    'DC Fast (CCS)',      2024,   28),
('Uttarakhand',    'DC CHAdeMO',         2024,    8),
('Uttarakhand',    'Bharat AC-001',      2024,    8),
('Uttarakhand',    'Bharat DC-001',      2024,    5),
('Chhattisgarh',   'AC Slow (Type 2)',   2024,   48),
('Chhattisgarh',   'DC Fast (CCS)',      2024,   37),
('Chhattisgarh',   'DC CHAdeMO',         2024,   11),
('Chhattisgarh',   'Bharat AC-001',      2024,   11),
('Chhattisgarh',   'Bharat DC-001',      2024,    5),
('Manipur',        'Bharat AC-001',      2024,   48),
('Meghalaya',      'Bharat AC-001',      2024,   42),
('Tripura',        'Bharat AC-001',      2024,   36),
('Sikkim',         'Bharat AC-001',      2024,   28),
('Nagaland',       'Bharat AC-001',      2024,   24),
('Arunachal Pradesh','Bharat AC-001',    2024,   18)
ON DUPLICATE KEY UPDATE station_count = VALUES(station_count);


-- =============================================================
-- Verify row counts after seed
-- =============================================================
SELECT 'ev_registrations' AS tbl, COUNT(*) AS rows FROM ev_registrations
UNION ALL
SELECT 'charging_stations',       COUNT(*)        FROM charging_stations;
