/**
 * generate_seed.js
 * Reads ev_adoption_analysis_dataset_4000.csv and produces:
 *   07_seed_real_data.sql     — ev_registrations INSERT from real dataset
 *   08_seed_real_charging.sql — charging_stations UPDATE from real dataset charger counts
 */

const fs = require('fs');
const path = require('path');

const CSV_PATH = path.join(__dirname, 'ev_adoption_analysis_dataset_4000.csv');
const OUT_EV   = path.join(__dirname, '07_seed_real_data.sql');
const OUT_CS   = path.join(__dirname, '08_seed_real_charging.sql');

const lines = fs.readFileSync(CSV_PATH, 'utf8').split('\n').filter(Boolean);
const rows  = lines.slice(1).map(l => {
  const v = l.split(',');
  return {
    id:           v[0],
    year:         parseInt(v[1]),
    month:        parseInt(v[2]),
    state:        v[3].trim(),
    tier:         v[4].trim(),
    cat:          v[5].trim(),
    mfr:          v[6].trim(),
    model:        v[7].trim(),
    battery:      parseFloat(v[8]),
    range:        parseInt(v[9]),
    price:        parseFloat(v[10]),
    subsidy:      parseInt(v[11]) || 0,
    chargeHours:  parseFloat(v[12]),
    chargers:     parseInt(v[13]) || 0,
    petrol:       parseFloat(v[14]),
    ageGroup:     v[15].trim(),
    income:       v[16].trim(),
    usage:        v[17].trim(),
    homeCharge:   v[18].trim(),
    co2:          parseFloat(v[19]),
    satisfaction: parseFloat(v[20]),
    driver:       v[21] ? v[21].trim() : ''
  };
});

const esc = s => s ? s.replace(/'/g, "''") : '';

// ── Vehicle category mapping ────────────────────────────────────────────────
const CAT_MAP = {
  '2-Wheeler':          'Two-Wheeler',
  '3-Wheeler':          'Three-Wheeler',
  '4-Wheeler Hatchback':'Four-Wheeler',
  '4-Wheeler SUV':      'Four-Wheeler',
  '4-Wheeler Sedan':    'Four-Wheeler',
  'Commercial Fleet':   'Bus/Heavy'
};

// ── 1. Aggregate ev_registrations: year × state × vehicle_type × manufacturer ─
const evAgg = {};
rows.forEach(r => {
  const vtype = CAT_MAP[r.cat] || r.cat;
  const key   = `${r.year}|${r.state}|${vtype}|${r.mfr}`;
  if (!evAgg[key]) {
    evAgg[key] = { year: r.year, state: r.state, tier: r.tier, vtype, mfr: r.mfr, count: 0 };
  }
  evAgg[key].count++;
});

const evRows = Object.values(evAgg).sort((a, b) =>
  a.year - b.year || a.state.localeCompare(b.state) || a.mfr.localeCompare(b.mfr)
);

// ── 2. Aggregate charging stations: state × year (max chargers in district) ─
// Use average chargers per state per year (represents public charger density)
const csAgg = {}; // state -> year -> { sum, count }
rows.forEach(r => {
  if (!csAgg[r.state]) csAgg[r.state] = {};
  if (!csAgg[r.state][r.year]) csAgg[r.state][r.year] = { sum: 0, count: 0, max: 0 };
  csAgg[r.state][r.year].sum   += r.chargers;
  csAgg[r.state][r.year].count += 1;
  csAgg[r.state][r.year].max    = Math.max(csAgg[r.state][r.year].max, r.chargers);
});

// ── Build EV registrations SQL ───────────────────────────────────────────────
let evSql = `-- ============================================================
-- 07_seed_real_data.sql
-- Auto-generated from ev_adoption_analysis_dataset_4000.csv
-- 4000 records covering 10 states, 2019–2026, 10 manufacturers
-- ============================================================

USE ev_adoption_db;

-- Clear existing sample & previous real data
DELETE FROM ev_registrations WHERE data_source IN ('Sample', 'RealDataset');

-- Insert aggregated EV registrations from real dataset
-- (each row = count of purchase records per year/state/type/brand)
INSERT INTO ev_registrations
  (state_id, city, registration_year, vehicle_category, vehicle_type,
   ev_brand, total_registrations, data_source, is_verified)
VALUES\n`;

const evValStrs = evRows.map(r =>
  `  ((SELECT id FROM states WHERE state_name = '${esc(r.state)}' LIMIT 1), ` +
  `'${esc(r.tier)}', ${r.year}, '${esc(r.vtype)}', '${esc(r.vtype)}', ` +
  `'${esc(r.mfr)}', ${r.count}, 'RealDataset', 1)`
);

evSql += evValStrs.join(',\n') + ';\n';
fs.writeFileSync(OUT_EV, evSql);
console.log(`✓ Written ${evValStrs.length} EV aggregate rows → ${OUT_EV}`);

// ── Build Charging Stations SQL ──────────────────────────────────────────────
// Use average chargers per district × estimated district count per state
const DISTRICT_COUNT = {
  'Delhi': 11, 'Gujarat': 33, 'Karnataka': 31, 'Kerala': 14,
  'Maharashtra': 36, 'Rajasthan': 33, 'Tamil Nadu': 38, 'Telangana': 33,
  'Uttar Pradesh': 75, 'West Bengal': 23
};

let csSql = `-- ============================================================
-- 08_seed_real_charging.sql
-- Charging station estimates derived from ev_adoption_analysis_dataset_4000.csv
-- Public_Chargers_In_District column, aggregated per state per year
-- ============================================================

USE ev_adoption_db;

DELETE FROM charging_stations WHERE data_source IN ('Sample', 'RealDataset');

INSERT INTO charging_stations
  (state_id, city, station_name, charger_type, station_count,
   installation_year, operator, data_source, is_verified)
VALUES\n`;

const csValStrs = [];
const chargerTypes = [
  { type: 'AC Slow (Type 2)', share: 0.42 },
  { type: 'DC Fast (CCS)',    share: 0.28 },
  { type: 'Bharat AC-001',   share: 0.18 },
  { type: 'DC CHAdeMO',      share: 0.08 },
  { type: 'Bharat DC-001',   share: 0.04 }
];

Object.entries(csAgg).forEach(([state, yearData]) => {
  const districts = DISTRICT_COUNT[state] || 20;
  Object.entries(yearData).forEach(([year, d]) => {
    const avgChargers = Math.round(d.sum / d.count);
    // Total estimated stations = avg chargers per district × districts
    const totalStations = avgChargers * districts;
    chargerTypes.forEach(ct => {
      const count = Math.max(1, Math.round(totalStations * ct.share));
      csValStrs.push(
        `  ((SELECT id FROM states WHERE state_name = '${esc(state)}' LIMIT 1), ` +
        `'All Districts', 'Public EV Charger Network', '${esc(ct.type)}', ` +
        `${count}, ${year}, 'Various', 'RealDataset', 1)`
      );
    });
  });
});

csSql += csValStrs.join(',\n') + ';\n';
fs.writeFileSync(OUT_CS, csSql);
console.log(`✓ Written ${csValStrs.length} charging station rows → ${OUT_CS}`);

// ── Print summary stats for api.js mock data update ──────────────────────────
console.log('\n=== STATS FOR api.js mock data ===');

// Year totals
const yrMap = {};
rows.forEach(r => { yrMap[r.year] = (yrMap[r.year] || 0) + 1; });
console.log('Year totals (record count = registrations):');
Object.keys(yrMap).sort().forEach(y => console.log(`  ${y}: ${yrMap[y]}`));

// State totals
const stMap = {};
rows.forEach(r => { stMap[r.state] = (stMap[r.state] || 0) + 1; });
console.log('\nState totals:');
Object.entries(stMap).sort((a,b)=>b[1]-a[1]).forEach(([s,c]) => console.log(`  ${s}: ${c}`));

// Category totals
const catMap2 = {};
rows.forEach(r => {
  const vtype = CAT_MAP[r.cat] || r.cat;
  catMap2[vtype] = (catMap2[vtype] || 0) + 1;
});
console.log('\nCategory totals:');
Object.entries(catMap2).sort((a,b)=>b[1]-a[1]).forEach(([s,c]) => console.log(`  ${s}: ${c}`));

// Manufacturer totals
const mfrMap = {};
rows.forEach(r => { mfrMap[r.mfr] = (mfrMap[r.mfr] || 0) + 1; });
console.log('\nManufacturer totals:');
Object.entries(mfrMap).sort((a,b)=>b[1]-a[1]).forEach(([s,c]) => console.log(`  ${s}: ${c}`));

// Avg chargers 2026
console.log('\nAvg chargers in district by state (2026):');
Object.entries(csAgg).forEach(([state, yearData]) => {
  if (yearData[2026]) {
    const d = yearData[2026];
    console.log(`  ${state}: avg=${Math.round(d.sum/d.count)}, max=${d.max}`);
  }
});

// Market share
const total = rows.length;
console.log('\nCategory market share:');
Object.entries(catMap2).sort((a,b)=>b[1]-a[1]).forEach(([s,c]) => 
  console.log(`  ${s}: ${(c/total*100).toFixed(1)}%`));
