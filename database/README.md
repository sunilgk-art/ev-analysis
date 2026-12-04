# EV Adoption Analysis — Database

Complete MySQL database for the Electric Vehicle Adoption Analysis System.

---

## Database: `ev_adoption_db`

| Table | Type | Purpose |
|-------|------|---------|
| `states` | Reference | 37 Indian states + UTs with region classification |
| `ev_brands` | Reference | EV manufacturers with vehicle category |
| `ev_registrations` | Fact | EV registrations by state/city/year/category/brand |
| `charging_stations` | Fact | Charging stations by state/city/type/year |

Additional convenience objects:
- **4 Views**: `vw_state_ev_totals`, `vw_year_ev_totals`, `vw_brand_ev_totals`, `vw_city_charging`

---

## File Structure

```
database/
├── 01_schema.sql               ← DDL: CREATE TABLE, indexes, FK constraints, views
├── 02_seed_states.sql          ← Reference data: 37 states/UTs
├── 03_seed_ev_brands.sql       ← Reference data: 53 EV brands
├── 04_seed_ev_registrations.sql← ⚠ SAMPLE DATA: EV registrations 2019–2024
├── 05_seed_charging_stations.sql← ⚠ SAMPLE DATA: Charging stations
├── 06_queries.sql              ← 6 + 2 analytical SQL queries
├── db_config.py                ← Python Flask database configuration helper
└── README.md                   ← This file
```

> **⚠ Data Notice**: Files `04_*` and `05_*` contain **illustrative sample data**
> for development/testing purposes. All rows carry `data_source = 'Sample'` and
> `is_verified = 0`. See §"Replacing with Real Data" below.

---

## Prerequisites

| Requirement | Minimum Version |
|-------------|-----------------|
| MySQL Server | 8.0+ |
| MySQL client | 8.0+ |
| Python (optional) | 3.11+ for `db_config.py` |

---

## Import — Step by Step

### Option A: Command Line (recommended)

Run each script **in order** from your terminal:

```bash
# Step 1 — Schema (tables, indexes, views)
mysql -u root -p < 01_schema.sql

# Step 2 — States reference data
mysql -u root -p ev_adoption_db < 02_seed_states.sql

# Step 3 — EV brands reference data
mysql -u root -p ev_adoption_db < 03_seed_ev_brands.sql

# Step 4 — Sample EV registrations
mysql -u root -p ev_adoption_db < 04_seed_ev_registrations.sql

# Step 5 — Sample charging stations
mysql -u root -p ev_adoption_db < 05_seed_charging_stations.sql
```

### Option B: MySQL Workbench

1. Open MySQL Workbench → connect to your server.
2. **File → Open SQL Script** → select `01_schema.sql` → click **Execute (⚡)**.
3. Repeat for `02_seed_states.sql` through `05_seed_charging_stations.sql` **in order**.

### Option C: One-liner import (all files)

```bash
# PowerShell (Windows)
1,2,3,4,5 | ForEach-Object {
    $f = "0${_}_*.sql"
    if ($_ -eq 1) { mysql -u root -p < $f }
    else          { mysql -u root -p ev_adoption_db < $f }
}

# bash (Linux / macOS)
mysql -u root -p < 01_schema.sql
for f in 02_seed_states.sql 03_seed_ev_brands.sql 04_seed_ev_registrations.sql 05_seed_charging_stations.sql; do
    mysql -u root -p ev_adoption_db < "$f"
done
```

---

## Verify Import

After all files are loaded, run this quick check:

```sql
USE ev_adoption_db;

-- Table row counts
SELECT table_name, table_rows
FROM information_schema.tables
WHERE table_schema = 'ev_adoption_db'
  AND table_type = 'BASE TABLE';

-- Totals
SELECT
    (SELECT COUNT(*) FROM states)           AS states,
    (SELECT COUNT(*) FROM ev_brands)        AS brands,
    (SELECT COUNT(*) FROM ev_registrations) AS ev_rows,
    (SELECT SUM(total_registrations) FROM ev_registrations) AS total_ev,
    (SELECT COUNT(*) FROM charging_stations) AS cs_rows,
    (SELECT SUM(station_count) FROM charging_stations) AS total_chargers;
```

Expected approximate output:

| states | brands | ev_rows | total_ev | cs_rows | total_chargers |
|--------|--------|---------|----------|---------|----------------|
| 37 | 53 | ~180 | ~3,500,000 | ~170 | ~3,000 |

---

## Connect Flask to `ev_adoption_db`

### 1. Update `.env` in `backend/`

```ini
DB_NAME=ev_adoption_db
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_password_here
```

### 2. Test the connection

```bash
cd database
python db_config.py
```

Expected output:
```
Testing MySQL connection …
  Host:     localhost:3306
  User:     root
  Database: ev_adoption_db

[OK]  Connected to: ev_adoption_db  |  MySQL 8.x.x  |  2024-xx-xx xx:xx:xx
```

### 3. Using `db_config.py` in Flask

```python
# In your Flask app.py or config.py:
from database.db_config import get_flask_db_config

app = Flask(__name__)
app.config.update(get_flask_db_config())
```

Or using the mysql-connector-python pool directly (matches `backend/database.py`):

```python
from database.db_config import get_pool_kwargs
from mysql.connector import pooling

pool = pooling.MySQLConnectionPool(**get_pool_kwargs())
```

---

## Schema Design Notes

### Why denormalised `state` / `ev_brand` columns?

The `state` and `ev_brand` text columns are kept alongside `state_id` / `brand_id`
FK columns for two reasons:

1. **Bulk import**: VAHAN/MoRTH CSV dumps can be `LOAD DATA INFILE`'d directly
   into the text columns without a first-pass lookup.
2. **Query simplicity**: Avoids mandatory JOINs for every analytics query.

FKs are populated with an `UPDATE … JOIN` after the initial import.

### `data_source` / `is_verified` columns

Every row tracks where the data came from:

| `data_source` | `is_verified` | Meaning |
|---------------|---------------|---------|
| `'Sample'` | `0` | Illustrative seed data (this repo) |
| `'VAHAN'` | `1` | Official MoRTH VAHAN portal export |
| `'MoRTH'` | `1` | Ministry of Road Transport dataset |
| `'State-RTO'` | `0` | State RTO upload, pending verification |
| `'BEE'` | `1` | Bureau of Energy Efficiency (charging) |

---

## Replacing Sample Data with Real Data

### EV Registrations (VAHAN portal)

```sql
-- Step 1: Remove sample data
DELETE FROM ev_registrations WHERE data_source = 'Sample';

-- Step 2: Bulk load VAHAN export (adjust column mapping)
LOAD DATA INFILE '/path/to/vahan_ev_data.csv'
INTO TABLE ev_registrations
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(state, city, registration_year, vehicle_category, vehicle_type, ev_brand, total_registrations,
 @src, @ver)
SET
    data_source = 'VAHAN',
    is_verified = 1,
    state_id = (SELECT id FROM states WHERE state_name = state LIMIT 1),
    brand_id = (SELECT id FROM ev_brands WHERE brand_name = ev_brand LIMIT 1);
```

### Charging Stations (BEE / MoP)

```sql
DELETE FROM charging_stations WHERE data_source = 'Sample';

LOAD DATA INFILE '/path/to/bee_charging_stations.csv'
INTO TABLE charging_stations
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(state, city, station_name, charger_type, station_count, installation_year, operator)
SET
    data_source = 'BEE',
    is_verified = 1,
    state_id = (SELECT id FROM states WHERE state_name = state LIMIT 1);
```

---

## Running the Analytical Queries

```bash
mysql -u root -p ev_adoption_db < 06_queries.sql
```

Or open `06_queries.sql` in MySQL Workbench and run individual query blocks.

The 6 queries cover:

| # | Query | Key output |
|---|-------|-----------|
| 1 | Total EV Registrations | Grand total + category + BEV/PHEV split |
| 2 | State-wise EV Adoption | Per-state breakdown + charging station count + national share |
| 3 | Year-wise EV Growth | Annual totals + YoY absolute + YoY % |
| 4 | Top 10 EV-Adopting States | Ranked with national share + YoY growth |
| 5 | Vehicle Category Distribution | Count + % + BEV share per category |
| 6 | City-wise Charging Station Analysis | Stations + charger points + chargers-per-10k-EVs |

---

## Useful Admin Queries

```sql
-- Check data source breakdown
SELECT data_source, is_verified, COUNT(*), SUM(total_registrations)
FROM ev_registrations GROUP BY data_source, is_verified;

-- Check for unresolved FK references
SELECT DISTINCT state FROM ev_registrations
WHERE state_id IS NULL;

-- Index usage
SHOW INDEX FROM ev_registrations;
SHOW INDEX FROM charging_stations;
```
