# EV Adoption Analysis System

A full-stack web analytics project for exploring electric vehicle adoption across Indian states. It includes an interactive frontend, a Flask REST API, Pandas data processing, and optional MySQL integration.

## Features

- State-wise EV adoption analysis
- Year-on-year registration growth
- 2-wheeler, 3-wheeler, 4-wheeler, and bus/heavy vehicle trends
- Brand and market-share analysis
- Charging-station distribution
- EV adoption forecasts
- Interactive dashboard filters
- CSV import and export
- Demo data mode when MySQL is unavailable

## Project Structure

```text
ev-analysis/
|-- index.html
|-- dashboard.html
|-- analysis.html
|-- about.html
|-- styles/
|-- js/
|-- backend/
|   |-- app.py
|   |-- config.py
|   |-- database.py
|   |-- models.py
|   |-- routes/
|   |-- requirements.txt
|   `-- schema.sql
`-- database/
    |-- 01_schema.sql
    |-- 02_seed_states.sql
    |-- 03_seed_ev_brands.sql
    |-- 04_seed_ev_registrations.sql
    |-- 05_seed_charging_stations.sql
    `-- README.md
```

## Technology Stack

- Frontend: HTML5, CSS3, JavaScript
- Charts: Chart.js
- Backend: Python 3.11+, Flask
- Data processing: Pandas and NumPy
- Database: MySQL 8+
- API communication: Fetch API

## Prerequisites

- Python 3.11 or later
- MySQL 8.0 or later
- A modern browser

## Quick Start

### 1. Configure the database

Create the database and load the seed SQL files:

```powershell
cd "C:\Users\shashank kalyan\OneDrive\Desktop\IBM Project\ev-analysis"

mysql -u root -p < database\01_schema.sql
mysql -u root -p ev_adoption_db < database\02_seed_states.sql
mysql -u root -p ev_adoption_db < database\03_seed_ev_brands.sql
mysql -u root -p ev_adoption_db < database\04_seed_ev_registrations.sql
mysql -u root -p ev_adoption_db < database\05_seed_charging_stations.sql
```

### 2. Configure the Flask backend

Create `backend/.env` with MySQL credentials:

```ini
FLASK_ENV=development
FLASK_DEBUG=true
SECRET_KEY=replace-this-secret
PORT=5000

DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=ev_adoption_db

CORS_ORIGINS=http://localhost:5500,http://127.0.0.1:5500,null
```

Install dependencies and start Flask:

```powershell
cd backend
.\venv\Scripts\python.exe -m pip install -r requirements.txt
.\venv\Scripts\python.exe app.py
```

The API runs at `http://127.0.0.1:5000`.

### 3. Start the frontend

In a second terminal:

```powershell
cd "C:\Users\shashank kalyan\OneDrive\Desktop\IBM Project\ev-analysis"
.\backend\venv\Scripts\python.exe -m http.server 5500
```

Open `http://127.0.0.1:5500/index.html`.

## Demo Mode

The frontend contains real-dataset-derived demo data. If Flask or MySQL is unavailable, it automatically continues in demo mode instead of stopping the dashboard.

When MySQL is configured correctly, `js/api.js` uses the Flask API and reports an API-connected status.

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/health` | Flask and database health |
| GET | `/api/summary` | Dashboard KPIs |
| GET | `/api/states` | Available states |
| GET | `/api/years` | Available years |
| GET | `/api/ev-growth` | Year-wise EV growth |
| GET | `/api/state-analysis` | State-wise registration analysis |
| GET | `/api/vehicle-types` | Vehicle category distribution |
| GET | `/api/charging-stations` | Charging infrastructure data |
| GET | `/api/top-states` | Top states by registrations |
| GET | `/api/filter` | Filtered EV records |
| GET | `/api/brand-analysis` | Brand and market-share analysis |
| GET | `/api/prediction` | Future adoption forecast |
| GET | `/api/insights` | Generated data insights |
| GET | `/api/export/csv` | Download filtered CSV data |
| POST | `/api/import` | Upload CSV data |

## Verification

```powershell
curl.exe http://127.0.0.1:5000/api/health
curl.exe http://127.0.0.1:5500/index.html
```

## Troubleshooting

- **Database pool not initialised:** start MySQL and verify the credentials in `backend/.env`.
- **CORS error:** add the frontend origin to `CORS_ORIGINS`.
- **Port already in use:** stop the existing process or change `PORT` and `js/api.js`.
- **Demo data shown:** the backend health check failed or MySQL is unavailable.
- **Module not found:** use the virtual environment Python executable or run `pip install -r requirements.txt`.

## Additional Documentation

- [Backend setup](backend/README.md)
- [Database setup](database/README.md)
- [Complete setup guide](SETUP.md)
