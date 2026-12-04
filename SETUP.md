# EV Adoption Analysis System — Complete Setup Guide

Full integration of Frontend (HTML/CSS/JS) + Backend (Flask) + Database (MySQL) + Data Processing (Pandas).

---

## Project Structure

```
ev-analysis/
├── index.html                    ← Home page
├── dashboard.html                ← Interactive dashboard
├── analysis.html                 ← Deep analysis charts
├── about.html                    ← About page
├── styles/
│   ├── main.css                  ← Global styles
│   └── dashboard.css             ← Dashboard + new UI components
├── js/
│   ├── api.js                    ← Flask API connector (all endpoints)
│   ├── dashboard.js              ← Dashboard charts, filters, insights, import
│   ├── analysis.js               ← Analysis charts + brand + prediction
│   └── main.js                   ← Shared: navbar, sidebar, counters
├── backend/
│   ├── app.py                    ← Flask application factory
│   ├── config.py                 ← Env-var config
│   ├── database.py               ← MySQL connection pool
│   ├── models.py                 ← Pandas analytics (12 functions)
│   ├── data_importer.py          ← CSV import utility (CLI + API)
│   └── routes/
│       ├── summary.py            ← GET /api/summary
│       ├── states.py             ← GET /api/states
│       ├── years.py              ← GET /api/years
│       ├── ev_growth.py          ← GET /api/ev-growth
│       ├── state_analysis.py     ← GET /api/state-analysis
│       ├── vehicle_types.py      ← GET /api/vehicle-types
│       ├── charging_stations.py  ← GET /api/charging-stations
│       ├── top_states.py         ← GET /api/top-states
│       ├── filter_data.py        ← GET /api/filter
│       ├── brand_analysis.py     ← GET /api/brand-analysis  ← NEW
│       ├── prediction.py         ← GET /api/prediction       ← NEW
│       ├── insights.py           ← GET /api/insights         ← NEW
│       ├── export.py             ← GET /api/export/csv       ← NEW
│       └── import_data.py        ← POST /api/import          ← NEW
└── database/
    ├── 01_schema.sql             ← DDL + views
    ├── 02_seed_states.sql        ← 37 states/UTs
    ├── 03_seed_ev_brands.sql     ← 53 EV brands
    ├── 04_seed_ev_registrations.sql ← Sample EV data
    ├── 05_seed_charging_stations.sql ← Sample charging data
    ├── 06_queries.sql            ← 6 analytical queries
    └── db_config.py              ← Python DB config helper
```

---

## Prerequisites

| Tool | Minimum Version | Download |
|------|----------------|---------|
| Python | 3.11+ | python.org |
| MySQL Server | 8.0+ | mysql.com |
| Node.js *(optional)* | 18+ | For Live Server VS Code extension |

---

## Step 1 — Set Up the MySQL Database

```bash
# Import schema (creates ev_adoption_db)
mysql -u root -p < database/01_schema.sql

# Import reference data
mysql -u root -p ev_adoption_db < database/02_seed_states.sql
mysql -u root -p ev_adoption_db < database/03_seed_ev_brands.sql

# Import sample data
mysql -u root -p ev_adoption_db < database/04_seed_ev_registrations.sql
mysql -u root -p ev_adoption_db < database/05_seed_charging_stations.sql
```

**Verify:**
```sql
USE ev_adoption_db;
SELECT table_name, table_rows FROM information_schema.tables
WHERE table_schema = 'ev_adoption_db' AND table_type = 'BASE TABLE';
```

---

## Step 2 — Set Up the Flask Backend

```bash
cd ev-analysis/backend

# Create virtual environment
python -m venv venv

# Activate (Windows PowerShell)
.\venv\Scripts\Activate.ps1
# Activate (macOS/Linux)
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

---

## Step 3 — Configure Environment Variables

```bash
# Windows
copy .env.example .env
# macOS/Linux
cp .env.example .env
```

Edit `backend/.env`:
```ini
FLASK_ENV=development
FLASK_DEBUG=true
SECRET_KEY=change-me-to-random-string

DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_actual_mysql_password
DB_NAME=ev_adoption_db

CORS_ORIGINS=http://localhost:5500,http://127.0.0.1:5500,null
PORT=5000
```

**Test connection:**
```bash
python database/db_config.py
# Expected: [OK]  Connected to: ev_adoption_db  |  MySQL 8.x.x
```

---

## Step 4 — Start the Flask Server

```bash
cd backend
python app.py
```

Expected output:
```
INFO  MySQL connection pool created: host=localhost db=ev_adoption_db pool_size=5
INFO  Flask app ready | debug=True | CORS origins=[...]
INFO  * Running on http://0.0.0.0:5000
```

**Verify all endpoints:**
```bash
# Health check
curl http://localhost:5000/api/health

# Summary KPIs
curl http://localhost:5000/api/summary

# State analysis
curl "http://localhost:5000/api/state-analysis?state=Karnataka&year=2023"

# Brand analysis
curl http://localhost:5000/api/brand-analysis

# Prediction (3-year forecast)
curl "http://localhost:5000/api/prediction?horizon=3"

# Insights
curl http://localhost:5000/api/insights
```

---

## Step 5 — Connect the Frontend

Open `ev-analysis/js/api.js` and set line 1 of the `BASE_URL`:

```js
const BASE_URL = 'http://localhost:5000';
```

**Serve the frontend** (choose one):
- **VS Code Live Server**: Right-click `index.html` → Open with Live Server (default: port 5500)
- **Python HTTP server**: `python -m http.server 5500` from `ev-analysis/`
- **Direct file**: Double-click `index.html` (CORS origin `null` is allowed by default)

---

## Step 6 — Use the System

### Dashboard Page (`dashboard.html`)
| Feature | How |
|---------|-----|
| Filter by State | Sidebar → State dropdown → Apply |
| Filter by Year | Sidebar → Year dropdown → Apply |
| Filter by Category | Sidebar → Vehicle Type → Apply |
| Reset all filters | Sidebar → Reset Filters button |
| Download filtered data | Sidebar → Download CSV |
| View insights | Auto-generated panel below KPI cards |
| Import a CSV | Scroll to Import Dataset section |

### Analysis Page (`analysis.html`)
| Feature | How |
|---------|-----|
| State-wise chart | Toggle Bar/Line |
| Year-wise growth | Automatic |
| 2W vs 3W vs 4W | Line + stacked bar |
| Top 10 states | Horizontal bar + table |
| Charging distribution | Bar + doughnut |
| Brand analysis | Filter by category dropdown |
| Prediction | Select horizon (3/5/7/10 years) → Update |

---

## Step 7 — Import Real Government Datasets

### Option A: CLI script

```bash
cd backend

# Import VAHAN EV registrations CSV
python data_importer.py ev path/to/vahan_ev_data.csv VAHAN

# Import BEE charging stations CSV
python data_importer.py charging path/to/bee_stations.csv BEE
```

### Option B: Dashboard upload

1. Open `dashboard.html`
2. Scroll to **Import Dataset (CSV)** section
3. Select table: `ev_registrations` or `charging_stations`
4. Enter source label (e.g. `VAHAN`)
5. Choose CSV file → click **Import**

### Expected CSV column names

**EV Registrations CSV:**
```
state, city, registration_year, vehicle_category, vehicle_type, ev_brand, total_registrations
```
Common aliases are auto-detected: `State Name`, `Year`, `Vehicle Category`, `Fuel Type`, `Brand`, `Count`, etc.

**Charging Stations CSV:**
```
state, city, station_name, charger_type, station_count, installation_year, operator
```
Common aliases: `State`, `City`, `Station Name`, `Type`, `Count`, `Year`, `Operator`, etc.

### After importing real data, remove sample data:
```sql
DELETE FROM ev_registrations   WHERE data_source = 'Sample';
DELETE FROM charging_stations  WHERE data_source = 'Sample';
```

---

## API Reference — All 15 Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/health` | Server + DB health |
| GET | `/api/summary` | KPI totals |
| GET | `/api/states` | State list |
| GET | `/api/years` | Available years |
| GET | `/api/ev-growth` | Year-wise total + YoY% |
| GET | `/api/state-analysis` | State-wise data `[?state&year&vehicle_type]` |
| GET | `/api/vehicle-types` | Category distribution `[?state&year]` |
| GET | `/api/charging-stations` | Charging data `[?state]` |
| GET | `/api/top-states` | Top N states `[?limit]` |
| GET | `/api/filter` | Filtered raw rows `?state&year&vehicle_type` |
| GET | `/api/brand-analysis` | Brand rankings `[?category&state&year&limit]` |
| GET | `/api/prediction` | Forecast `[?horizon&state&category]` |
| GET | `/api/insights` | Auto-generated text insights |
| GET | `/api/export/csv` | Download CSV `[?state&year&vehicle_type]` |
| POST | `/api/import` | Upload CSV `(file, table, source)` |

---

## Common Errors and Fixes

| Error | Cause | Fix |
|-------|-------|-----|
| `RuntimeError: Database pool not initialised` | MySQL not running or wrong credentials | Start MySQL; check `.env` |
| `CORS error` in browser | Frontend origin not in `CORS_ORIGINS` | Add origin to `.env` and restart |
| Charts show demo data | `BASE_URL` is empty | Set `BASE_URL = 'http://localhost:5000'` in `api.js` |
| `ModuleNotFoundError` | venv not activated | Activate venv and re-run |
| Import fails: `Missing required column` | Column names don't match | Check CSV headers; use aliases listed above |
| `422 Unprocessable` on import | Validation error | Check the `message` field in the JSON response |

---

## Production Deployment

```bash
# Start with Gunicorn (4 workers)
gunicorn -w 4 -b 0.0.0.0:5000 "app:create_app()"
```

Set in `.env`:
```ini
FLASK_ENV=production
FLASK_DEBUG=false
CORS_ORIGINS=https://yourdomain.com
```

Configure Nginx to reverse-proxy `/api/` to `localhost:5000` and serve static HTML from `ev-analysis/`.
