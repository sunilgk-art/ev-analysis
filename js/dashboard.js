/**
 * dashboard.js — Dashboard Page Charts & Logic
 * Charts: State Bar, Vehicle Pie, Year Line, Charging Bar
 * Features: KPI cards, filters, table, chart type toggle, refresh
 */

(function () {
  'use strict';

  // Chart instances (kept for destroy on re-render)
  const charts = {};

  // Current filter state
  const filters = { state: 'all', year: 'all', vehicle: 'all' };

  /* ── Utility shorthand ──────────────────────────────────── */
  const $ = id => document.getElementById(id);
  const C = EVUtils.chartColors;
  const baseOpts = EVUtils.chartDefaults;

  /* ── Deep-merge chart options ───────────────────────────── */
  function mergeOpts(extra) {
    return {
      responsive: true,
      maintainAspectRatio: false,
      plugins: {
        ...baseOpts.plugins,
        ...(extra.plugins || {})
      },
      scales: extra.scales !== undefined
        ? extra.scales
        : baseOpts.scales,
      ...extra
    };
  }

  /* ── Show / hide loader ─────────────────────────────────── */
  function showLoader(show) {
    const overlay = $('loader-overlay');
    if (overlay) overlay.classList.toggle('hidden', !show);
  }

  /* ── Update "last updated" timestamp ───────────────────── */
  function updateTimestamp() {
    const el = $('last-updated');
    if (el) el.textContent = 'Last updated: ' + new Date().toLocaleTimeString('en-IN');
  }

  /* ── Destroy a chart safely ─────────────────────────────── */
  function destroyChart(key) {
    if (charts[key]) { charts[key].destroy(); delete charts[key]; }
  }

  /* ═══════════════════════════════════════════════════════════
     KPI CARDS
  ═══════════════════════════════════════════════════════════ */
  async function loadKPIs() {
    try {
      const data = await EVApi.getKPISummary(buildFilters());

      EVUtils.animateKPI('kpi-val-registrations', data.total_registrations);
      $('kpi-val-states').textContent     = data.total_states;
      EVUtils.animateKPI('kpi-val-stations', data.total_stations);
      $('kpi-val-category').textContent   = data.top_category;

      if (data.registration_delta) {
        const d = $('kpi-delta-registrations');
        if (d) { d.textContent = data.registration_delta; d.className = 'kpi-delta positive'; }
      }
      if (data.station_delta) {
        const d = $('kpi-delta-stations');
        if (d) { d.textContent = data.station_delta; d.className = 'kpi-delta positive'; }
      }
    } catch (err) {
      console.error('KPI load error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 1: State Bar (top 10 states)
  ═══════════════════════════════════════════════════════════ */
  async function loadStateBarChart(type = 'bar') {
    destroyChart('stateBar');
    const ctx = $('stateBarChart');
    if (!ctx) return;

    try {
      const rawData = await EVApi.getStateWise(buildFilters());
      const top10 = rawData
        .sort((a, b) => b.total_ev - a.total_ev)
        .slice(0, 10);

      const labels = top10.map(d => d.state.replace(' Pradesh', ' Pr.'));
      const values = top10.map(d => d.total_ev);

      const isHorizontal = type === 'horizontalBar';
      const chartType    = 'bar';

      const datasetProps = isHorizontal
        ? {}
        : { borderRadius: 5, borderSkipped: false };

      charts.stateBar = new Chart(ctx, {
        type: chartType,
        data: {
          labels,
          datasets: [{
            label: 'EV Registrations',
            data: values,
            backgroundColor: C.palette.map(c => c + 'CC'),
            borderColor:     C.palette,
            borderWidth: 1.5,
            ...datasetProps
          }]
        },
        options: mergeOpts({
          indexAxis: isHorizontal ? 'y' : 'x',
          plugins: {
            legend: { display: false },
            tooltip: {
              ...baseOpts.plugins.tooltip,
              callbacks: {
                label: ctx => ' ' + EVUtils.formatNumber(ctx.parsed[isHorizontal ? 'x' : 'y']) + ' EVs'
              }
            }
          },
          scales: {
            x: {
              grid: { color: 'rgba(0,0,0,.04)' },
              ticks: { color: '#64748b', font: { size: 11 } }
            },
            y: {
              grid: { color: 'rgba(0,0,0,.06)' },
              ticks: { color: '#64748b', font: { size: 11 } }
            }
          }
        })
      });
    } catch (err) {
      console.error('State bar chart error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 2: Vehicle Type Pie
  ═══════════════════════════════════════════════════════════ */
  async function loadVehiclePieChart() {
    destroyChart('vehiclePie');
    const ctx = $('vehiclePieChart');
    if (!ctx) return;

    try {
      const data = await EVApi.getVehicleTypes(buildFilters());
      const labels = data.map(d => d.type);
      const values = data.map(d => d.percentage);

      charts.vehiclePie = new Chart(ctx, {
        type: 'doughnut',
        data: {
          labels,
          datasets: [{
            data: values,
            backgroundColor: [C.green, C.blue, C.amber, C.purple],
            borderWidth: 2,
            borderColor: '#ffffff',
            hoverOffset: 8
          }]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          cutout: '64%',
          plugins: {
            legend: {
              position: 'bottom',
              labels: {
                font: { family: "'Segoe UI', system-ui, sans-serif", size: 12 },
                color: '#64748b',
                padding: 16
              }
            },
            tooltip: {
              ...baseOpts.plugins.tooltip,
              callbacks: {
                label: ctx => ` ${ctx.label}: ${ctx.parsed}%`
              }
            }
          }
        }
      });
    } catch (err) {
      console.error('Vehicle pie chart error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 3: Year-wise Line
  ═══════════════════════════════════════════════════════════ */
  async function loadYearLineChart() {
    destroyChart('yearLine');
    const ctx = $('yearLineChart');
    if (!ctx) return;

    try {
      const data = await EVApi.getYearWise();
      const labels = data.map(d => d.year.toString());
      const values = data.map(d => d.total_ev);

      charts.yearLine = new Chart(ctx, {
        type: 'line',
        data: {
          labels,
          datasets: [{
            label: 'Total EV Registrations',
            data: values,
            borderColor:     C.green,
            backgroundColor: C.greenAlpha,
            fill: true,
            tension: 0.42,
            pointBackgroundColor: C.green,
            pointRadius: 5,
            pointHoverRadius: 8,
            borderWidth: 2.5
          }]
        },
        options: mergeOpts({
          plugins: {
            legend: { display: false },
            tooltip: {
              ...baseOpts.plugins.tooltip,
              callbacks: {
                label: ctx => ' ' + EVUtils.formatNumber(ctx.parsed.y) + ' EVs'
              }
            }
          },
          scales: {
            x: {
              grid: { display: false },
              ticks: { color: '#64748b', font: { size: 11 } }
            },
            y: {
              grid: { color: 'rgba(0,0,0,.06)' },
              ticks: {
                color: '#64748b',
                font: { size: 11 },
                callback: v => EVUtils.formatNumber(v)
              }
            }
          }
        })
      });
    } catch (err) {
      console.error('Year line chart error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 4: Charging Stations Bar
  ═══════════════════════════════════════════════════════════ */
  async function loadChargingBarChart() {
    destroyChart('chargingBar');
    const ctx = $('chargingBarChart');
    if (!ctx) return;

    try {
      const data = await EVApi.getChargingStations();
      const top = data.by_state.slice(0, 10);
      const labels = top.map(d => d.state.replace(' Pradesh', ' Pr.'));
      const values = top.map(d => d.count);

      charts.chargingBar = new Chart(ctx, {
        type: 'bar',
        data: {
          labels,
          datasets: [{
            label: 'Charging Stations',
            data: values,
            backgroundColor: C.blue + 'CC',
            borderColor:     C.blue,
            borderWidth: 1.5,
            borderRadius: 5,
            borderSkipped: false
          }]
        },
        options: mergeOpts({
          plugins: {
            legend: { display: false },
            tooltip: {
              ...baseOpts.plugins.tooltip,
              callbacks: { label: ctx => ` ${ctx.parsed.y} stations` }
            }
          },
          scales: baseOpts.scales
        })
      });
    } catch (err) {
      console.error('Charging bar chart error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     DATA TABLE
  ═══════════════════════════════════════════════════════════ */
  let tableData = [];

  async function loadTable() {
    const tbody = $('ev-table-body');
    if (!tbody) return;
    try {
      tableData = await EVApi.getStateWise(buildFilters());
      renderTable(tableData);
    } catch (err) {
      tbody.innerHTML = '<tr><td colspan="7" class="table-loading">Failed to load data.</td></tr>';
    }
  }

  function renderTable(rows) {
    const tbody = $('ev-table-body');
    if (!tbody) return;
    if (!rows || rows.length === 0) {
      tbody.innerHTML = '<tr><td colspan="7" class="table-loading">No data found.</td></tr>';
      return;
    }

    const sorted = [...rows].sort((a, b) => b.total_ev - a.total_ev);
    tbody.innerHTML = sorted.map((row, i) => {
      const growth = parseFloat(row.yoy_growth);
      const badge = growth >= 0
        ? `<span class="growth-badge up"><i class="fas fa-arrow-up"></i> ${growth}%</span>`
        : `<span class="growth-badge down"><i class="fas fa-arrow-down"></i> ${Math.abs(growth)}%</span>`;
      return `
        <tr>
          <td>${i + 1}</td>
          <td><strong>${row.state}</strong></td>
          <td>${EVUtils.formatNumber(row.total_ev)}</td>
          <td>${EVUtils.formatNumber(row.two_wheeler)}</td>
          <td>${EVUtils.formatNumber(row.four_wheeler)}</td>
          <td>${EVUtils.formatNumber(row.charging_stations)}</td>
          <td>${badge}</td>
        </tr>`;
    }).join('');
  }

  /* ── Table search ─────────────────────────────────────── */
  function initTableSearch() {
    const searchInput = $('table-search');
    if (!searchInput) return;
    searchInput.addEventListener('input', () => {
      const q = searchInput.value.toLowerCase();
      const filtered = q
        ? tableData.filter(r => r.state.toLowerCase().includes(q))
        : tableData;
      renderTable(filtered);
    });
  }

  /* ═══════════════════════════════════════════════════════════
     FILTERS
  ═══════════════════════════════════════════════════════════ */
  function buildFilters() {
    const f = {};
    if (filters.state !== 'all') f.state = filters.state;
    if (filters.year  !== 'all') f.year  = filters.year;
    if (filters.vehicle !== 'all') f.type = filters.vehicle;
    return f;
  }

  async function populateStateDropdown() {
    const sel = $('sb-state');
    if (!sel) return;
    try {
      const states = await EVApi.getStatesList();
      states.forEach(s => {
        const opt = document.createElement('option');
        opt.value = s;
        opt.textContent = s;
        sel.appendChild(opt);
      });
    } catch (err) {
      console.error('States list error:', err);
    }
  }

  async function populateYearDropdown() {
    const sel = $('sb-year');
    if (!sel) return;
    try {
      const years = await EVApi.getYearsList();
      // Remove any existing options except the first "All Years"
      while (sel.options.length > 1) sel.remove(1);
      years.sort((a, b) => a - b).forEach(yr => {
        const opt = document.createElement('option');
        opt.value = yr;
        opt.textContent = yr;
        sel.appendChild(opt);
      });
    } catch (err) {
      console.error('Years list error:', err);
    }
  }

  /* ── Filter badge helper ─────────────────────────────────── */
  function updateFilterBadge() {
    const badge = $('filter-badge');
    if (!badge) return;
    const active = filters.state !== 'all' || filters.year !== 'all' || filters.vehicle !== 'all';
    badge.classList.toggle('hidden', !active);
  }

  function initFilters() {
    const stateEl   = $('sb-state');
    const yearEl    = $('sb-year');
    const vehicleEl = $('sb-vehicle');
    const applyBtn  = $('apply-filters-btn');
    const resetBtn  = $('reset-filters-btn');
    const downloadBtn = $('download-csv-btn');

    if (stateEl)   stateEl.addEventListener  ('change', e => { filters.state   = e.target.value; updateFilterBadge(); });
    if (yearEl)    yearEl.addEventListener   ('change', e => { filters.year    = e.target.value; updateFilterBadge(); });
    if (vehicleEl) vehicleEl.addEventListener('change', e => { filters.vehicle = e.target.value; updateFilterBadge(); });

    if (applyBtn) {
      applyBtn.addEventListener('click', () => loadAllData());
    }

    // ── Reset filters ───────────────────────────────────────
    if (resetBtn) {
      resetBtn.addEventListener('click', () => {
        filters.state   = 'all';
        filters.year    = 'all';
        filters.vehicle = 'all';
        if (stateEl)   stateEl.value   = 'all';
        if (yearEl)    yearEl.value    = 'all';
        if (vehicleEl) vehicleEl.value = 'all';
        updateFilterBadge();
        loadAllData();
      });
    }

    // ── Download CSV ────────────────────────────────────────
    if (downloadBtn) {
      downloadBtn.addEventListener('click', () => {
        EVApi.downloadCSV({
          state:        filters.state,
          year:         filters.year,
          vehicle_type: filters.vehicle,
        });
      });
    }
  }

  /* ── Chart type toggle buttons ───────────────────────── */
  function initChartToggleButtons() {
    document.querySelectorAll('.chart-btn[data-chart]').forEach(btn => {
      btn.addEventListener('click', () => {
        const group = btn.dataset.chart;
        // Remove active from siblings
        document.querySelectorAll(`.chart-btn[data-chart="${group}"]`).forEach(b => b.classList.remove('active'));
        btn.classList.add('active');
        const type = btn.dataset.type;
        if (group === 'state-bar') loadStateBarChart(type);
      });
    });
  }

  /* ── Refresh button ──────────────────────────────────── */
  function initRefresh() {
    const btn = $('refresh-btn');
    if (btn) {
      btn.addEventListener('click', () => {
        btn.innerHTML = '<i class="fas fa-sync-alt fa-spin"></i> Refreshing';
        btn.disabled = true;
        loadAllData().finally(() => {
          btn.innerHTML = '<i class="fas fa-sync-alt"></i> Refresh';
          btn.disabled = false;
        });
      });
    }
  }

  /* ═══════════════════════════════════════════════════════════
     INSIGHTS PANEL
  ═══════════════════════════════════════════════════════════ */
  async function loadInsights() {
    const section = $('insights-section');
    const grid    = $('insights-grid');
    if (!grid) return;
    try {
      const data = await EVApi.getInsights();
      if (!data || !data.length) return;
      grid.innerHTML = data.map(ins => `
        <div class="insight-card">
          <div class="insight-icon"><i class="fas ${ins.icon || 'fa-lightbulb'}"></i></div>
          <div class="insight-body">
            <div class="insight-value">${ins.value || ''}</div>
            <div class="insight-title">${ins.title}</div>
            <div class="insight-desc">${ins.description}</div>
          </div>
        </div>
      `).join('');
      if (section) section.style.display = '';
    } catch (err) {
      console.error('Insights error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CSV IMPORT PANEL
  ═══════════════════════════════════════════════════════════ */
  function initImportPanel() {
    const section     = $('import-section');
    const toggleBtn   = $('toggle-import-btn');
    const formWrap    = $('import-form-wrap');
    const submitBtn   = $('import-submit-btn');
    const resultEl    = $('import-result');

    if (!section) return;

    // Show import section only when Flask is online
    if (section) section.style.display = '';

    if (toggleBtn && formWrap) {
      toggleBtn.addEventListener('click', () => {
        const open = formWrap.style.display !== 'none';
        formWrap.style.display = open ? 'none' : 'block';
        toggleBtn.innerHTML = open
          ? '<i class="fas fa-chevron-down"></i> Show'
          : '<i class="fas fa-chevron-up"></i> Hide';
      });
    }

    if (submitBtn) {
      submitBtn.addEventListener('click', async () => {
        const fileInput = $('import-file');
        const tableSel  = $('import-table');
        const sourceFld = $('import-source');

        if (!fileInput || !fileInput.files.length) {
          showImportResult(resultEl, 'error', 'Please select a CSV file.');
          return;
        }

        const file   = fileInput.files[0];
        const table  = tableSel  ? tableSel.value  : 'ev_registrations';
        const source = sourceFld ? sourceFld.value || 'Upload' : 'Upload';

        const formData = new FormData();
        formData.append('file', file);
        formData.append('table', table);
        formData.append('source', source);

        submitBtn.disabled = true;
        submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Importing…';
        showImportResult(resultEl, 'info', 'Uploading and processing…');

        const res = await EVApi.importCSV(formData);

        submitBtn.disabled = false;
        submitBtn.innerHTML = '<i class="fas fa-upload"></i> Import';

        if (res.status === 'ok') {
          let msg = `✅ Imported <strong>${res.rows_imported}</strong> rows into <strong>${table}</strong>.`;
          if (res.rows_skipped) msg += ` Skipped: ${res.rows_skipped}.`;
          if (res.warnings && res.warnings.length) {
            msg += '<br><strong>Warnings:</strong><ul style="margin:6px 0 0 16px">'
                 + res.warnings.map(w => `<li>${w}</li>`).join('') + '</ul>';
          }
          showImportResult(resultEl, 'success', msg);
          // Reload dashboard data after successful import
          await loadAllData();
        } else {
          showImportResult(resultEl, 'error', `❌ ${res.message || 'Import failed.'}`);
        }
      });
    }
  }

  function showImportResult(el, type, html) {
    if (!el) return;
    el.className = `import-result import-result-${type}`;
    el.innerHTML = html;
    el.classList.remove('hidden');
  }

  /* ═══════════════════════════════════════════════════════════
     LOAD ALL
  ═══════════════════════════════════════════════════════════ */
  async function loadAllData() {
    showLoader(true);
    try {
      await Promise.all([
        loadKPIs(),
        loadStateBarChart(),
        loadVehiclePieChart(),
        loadYearLineChart(),
        loadChargingBarChart(),
        loadTable(),
        loadInsights(),
      ]);
      updateTimestamp();
    } catch (err) {
      console.error('Dashboard load error:', err);
    } finally {
      showLoader(false);
    }
  }

  /* ── Bootstrap ──────────────────────────────────────────── */
  document.addEventListener('DOMContentLoaded', async () => {
    await EVApi.init();
    await Promise.all([populateStateDropdown(), populateYearDropdown()]);
    initFilters();
    initChartToggleButtons();
    initTableSearch();
    initRefresh();
    initImportPanel();
    await loadAllData();
  });

})();
