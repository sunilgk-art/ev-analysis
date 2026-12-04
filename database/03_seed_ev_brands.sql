-- =============================================================================
-- FILE: 03_seed_ev_brands.sql
-- DATABASE: ev_adoption_db  →  TABLE: ev_brands
-- DATA TYPE: REFERENCE DATA (publicly known Indian EV brands)
--
-- SOURCE: VAHAN portal, company websites, SIAM India (publicly available)
-- HOW TO IMPORT:
--   mysql -u root -p ev_adoption_db < 03_seed_ev_brands.sql
-- =============================================================================

USE ev_adoption_db;

SET foreign_key_checks = 0;
TRUNCATE TABLE ev_brands;
SET foreign_key_checks = 1;

-- ── Two-Wheeler EV Brands ─────────────────────────────────────────────────────
INSERT INTO ev_brands (brand_name, vehicle_category, country_of_origin) VALUES
('Ola Electric',       'Two-Wheeler', 'India'),
('Ather Energy',       'Two-Wheeler', 'India'),
('Bajaj Chetak',       'Two-Wheeler', 'India'),
('TVS iQube',          'Two-Wheeler', 'India'),
('Hero Electric',      'Two-Wheeler', 'India'),
('Ampere Vehicles',    'Two-Wheeler', 'India'),
('Okinawa Autotech',   'Two-Wheeler', 'India'),
('Pure EV',            'Two-Wheeler', 'India'),
('Revolt Motors',      'Two-Wheeler', 'India'),
('Bounce Infinity',    'Two-Wheeler', 'India'),
('Bgauss',             'Two-Wheeler', 'India'),
('Kabira Mobility',    'Two-Wheeler', 'India'),
('Epluto 7G',          'Two-Wheeler', 'India'),
('Jitendra EV',        'Two-Wheeler', 'India'),
('Wardwizard Joys',    'Two-Wheeler', 'India'),
('Honda Activa E',     'Two-Wheeler', 'Japan'),
('Yamaha E01',         'Two-Wheeler', 'Japan'),
('Suzuki Avenis E',    'Two-Wheeler', 'Japan');

-- ── Three-Wheeler EV Brands ───────────────────────────────────────────────────
INSERT INTO ev_brands (brand_name, vehicle_category, country_of_origin) VALUES
('Mahindra Treo',      'Three-Wheeler', 'India'),
('Piaggio Ape E-City', 'Three-Wheeler', 'Italy'),
('Kinetic Green',      'Three-Wheeler', 'India'),
('Lohia Auto',         'Three-Wheeler', 'India'),
('Saarthi EV',         'Three-Wheeler', 'India'),
('YC Electric',        'Three-Wheeler', 'India'),
('Euler Motors',       'Three-Wheeler', 'India'),
('Omega Seiki',        'Three-Wheeler', 'India');

-- ── Four-Wheeler EV Brands ────────────────────────────────────────────────────
INSERT INTO ev_brands (brand_name, vehicle_category, country_of_origin) VALUES
('Tata Nexon EV',      'Four-Wheeler', 'India'),
('Tata Tigor EV',      'Four-Wheeler', 'India'),
('Tata Punch EV',      'Four-Wheeler', 'India'),
('MG ZS EV',           'Four-Wheeler', 'UK'),
('MG Comet EV',        'Four-Wheeler', 'UK'),
('Hyundai Kona EV',    'Four-Wheeler', 'South Korea'),
('Hyundai Ioniq 5',    'Four-Wheeler', 'South Korea'),
('Kia EV6',            'Four-Wheeler', 'South Korea'),
('BYD Atto 3',         'Four-Wheeler', 'China'),
('BYD Seal',           'Four-Wheeler', 'China'),
('Mercedes EQS',       'Four-Wheeler', 'Germany'),
('BMW iX',             'Four-Wheeler', 'Germany'),
('Audi e-tron',        'Four-Wheeler', 'Germany'),
('Volvo XC40 Recharge','Four-Wheeler', 'Sweden'),
('Mahindra XEV 9e',    'Four-Wheeler', 'India'),
('Mahindra BE 6e',     'Four-Wheeler', 'India'),
('Citroen eC3',        'Four-Wheeler', 'France'),
('Maruti Suzuki e Vitara','Four-Wheeler','Japan'),
('Toyota bZ4X',        'Four-Wheeler', 'Japan');

-- ── Bus / Heavy EV Brands ─────────────────────────────────────────────────────
INSERT INTO ev_brands (brand_name, vehicle_category, country_of_origin) VALUES
('Tata Motors (Bus)',   'Bus', 'India'),
('Olectra Greentech',   'Bus', 'India'),
('Switch Mobility',     'Bus', 'UK'),
('JBM Auto',            'Bus', 'India'),
('Ashok Leyland iLCV',  'Bus', 'India'),
('PMI Electro Mobility','Bus', 'India'),
('EVEY Trans',          'Bus', 'India'),
('VE Commercial',       'Bus', 'India');

-- Verify
SELECT vehicle_category, COUNT(*) AS brand_count
FROM ev_brands
GROUP BY vehicle_category
ORDER BY vehicle_category;
