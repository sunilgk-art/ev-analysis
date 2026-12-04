# EV Adoption Analysis System — Backend

Flask REST API backend for the Electric Vehicle Adoption Analysis System.  
Serves data from a **MySQL** database through Pandas-powered analytics.

---

## Project Structure

```
backend/
├── app.py                      ← Flask application factory + server entry-point
├── config.py                   ← Config loaded from environment variables
├── database.py                 ← MySQL connection pool (mysql-connector-python)
├── models.py                   ← Pandas data-cleaning & analytics layer
├── routes/
│   ├── __init__.py
│   ├── summary.py              ← GET /api/summary
│   ├── states.py               ← GET /api/states
│   ├── years.py                ← GET /api/years
│   ├── ev_growth.py            ← GET /api/ev-growth
│   ├── state_analysis.py       ← GET /api/state-analysis
│   ├── vehicle_types.py        ← GET /api/vehicle-types
│   ├── charging_stations.py    ← GET /api/charging-stations
│   ├── top_states.py           ← GET /api/top-states
│   └── filter_data.py          ← GET /api/filter
├── schema.sql                  ← MySQL DDL + full seed data
├── requirements.txt
├── .env.example                ← Copy → .env and fill credentials
└── README.md
```

---

## Prerequisites

| Tool | Minimum Version |
|------|----------------|
| Python | 3.11+ |
| MySQL Server | 8.0+ |
| pip | 23+ |

---

## Setup — Step by Step

### 1. Clone / navigate to the backend directory

```bash
cd ev-analysis/backend
```

### 2. Create and activate a virtual environment

```bash
# Windows (PowerShell)
python -m venv venv
.\venv\Scripts\Activate.ps1

# macOS / Linux
python3 -m venv venv
source venv/bin/activate
```

### 3. Install Python dependencies

```bash
pip install -r requirements.txt
```

### 4. Set up the MySQL database

Log in to MySQL and run the schema script:

```bash
mysql -u root -p < schema.sql
```

This will:
- Create the `ev_analysis_db` database
- Create `ev_registrations` and `charging_stations` tables
- Insert seed data for 28 Indian states × 6 years (2019–2024)

### 5. Configure environment variables

```bash
# Copy the example file
cp .env.example .env      # macOS/Linux
copy .env.example .env    # Windows

# Edit .env and set your MySQL password:
DB_PASSWORD=your_mysql_password_here
```

Key variables in `.env`:

| Variable | Default | Description |
|----------|---------|-------------|
| `FLASK_ENV` | `development` | `development` or `production` |
| `FLASK_DEBUG` | `true` | Auto-reload in dev mode |
| `DB_HOST` | `localhost` | MySQL host |
| `DB_PORT` | `3306` | MySQL port |
| `DB_USER` | `root` | MySQL username |
| `DB_PASSWORD` | *(empty)* | MySQL password — **must be set** |
| `DB_NAME` | `ev_analysis_db` | Database name |
| `CORS_ORIGINS` | `http://localhost:5500,...` | Comma-separated allowed origins |
| `PORT` | `5000` | Flask server port |

### 6. Run the Flask development server

```bash
python app.py
```

You should see:

```
INFO  Flask app ready | debug=True | CORS origins=[...]
INFO  * Running on http://0.0.0.0:5000
```

### 7. Connect the frontend

Open `ev-analysis/js/api.js` and set:

```js
const BASE_URL = 'http://localhost:5000';
```

Then open `ev-analysis/index.html` in your browser (or serve via Live Server on port 5500).

---

## API Reference

All endpoints return JSON in this envelope:

```json
{
  "status": "ok",
  "data": { ... }
}
```

Errors return:

```json
{
  "status": "error",
  "message": "Human-readable description"
}
```

### Endpoints

| Method | URL | Description |
|--------|-----|-------------|
| GET | `/api/health` | Server + DB health check |
| GET | `/api/summary` | KPI totals (registrations, states, stations, top category) |
| GET | `/api/states` | Sorted list of all state names |
| GET | `/api/years` | Sorted list of available years |
| GET | `/api/ev-growth` | Year-wise totals with YoY % change |
| GET | `/api/state-analysis` | Per-state totals (optional filters below) |
| GET | `/api/vehicle-types` | Category distribution: 2W / 3W / 4W / Bus |
| GET | `/api/charging-stations` | Station counts by state and type |
| GET | `/api/top-states` | Top N states ranked by total EVs |
| GET | `/api/filter` | Raw filtered rows (requires ≥1 filter param) |

### Query Parameters

#### `/api/state-analysis`
| Param | Type | Example | Description |
|-------|------|---------|-------------|
| `state` | string | `Karnataka` | Filter to one state |
| `year` | int | `2023` | Filter to one year |
| `vehicle_type` | enum | `2W` / `3W` / `4W` / `bus` | Project to one category |

#### `/api/vehicle-types`
| Param | Type | Description |
|-------|------|-------------|
| `state` | string | Restrict to a state |
| `year` | int | Restrict to a year |

#### `/api/charging-stations`
| Param | Type | Description |
|-------|------|-------------|
| `state` | string | Restrict to a state |

#### `/api/top-states`
| Param | Type | Default | Description |
|-------|------|---------|-------------|
| `limit` | int | `10` | Number of states (1–28) |

#### `/api/filter`
Requires **at least one** of: `state`, `year`, `vehicle_type`

---

## Production Deployment

Use **Gunicorn** with multiple workers:

```bash
gunicorn -w 4 -b 0.0.0.0:5000 "app:create_app()"
```

For Nginx + Gunicorn, proxy `/api/` requests to `localhost:5000`.

Set `FLASK_ENV=production` and `FLASK_DEBUG=false` in `.env`.

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `RuntimeError: Database pool not initialised` | MySQL is not running or credentials are wrong |
| `Access denied for user` | Check `DB_USER` and `DB_PASSWORD` in `.env` |
| CORS errors in browser | Add the frontend's origin to `CORS_ORIGINS` in `.env` |
| `ModuleNotFoundError` | Run `pip install -r requirements.txt` in the activated venv |
| Empty chart data | Run `schema.sql` to seed the database |

---

## Data Flow

```
Browser (HTML/JS)
    │
    │  HTTP GET /api/<endpoint>?filters
    ▼
Flask Route Blueprint
    │
    │  calls function in
    ▼
models.py  (Pandas data cleaning + aggregation)
    │
    │  query_to_df() / execute_query()
    ▼
database.py  (mysql-connector-python pool)
    │
    ▼
MySQL ev_analysis_db
```
