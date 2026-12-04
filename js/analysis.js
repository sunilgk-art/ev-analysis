/**
 * analysis.js — Analysis Page Charts & Logic
 * Charts:
 *   1. stateAdoptionChart   — All-state bar/line
 *   2. yearGrowthChart      — Year-wise total line
 *   3. yoyGrowthChart       — YoY growth rate bar
 *   4. twFwLineChart        — 2W vs 4W annual line
 *   5. twFwStackedChart     — 2W vs 4W stacked bar (top 8 states)
 *   6. top10Chart           — Top 10 states horizontal bar
 *   7. chargingStateChart   — Charging stations per state bar
 *   8. chargingTypePie      — Charging type doughnut
 */

(function () {
  'use strict';

  const charts = {};
  const C      = EVUtils.chartColors;
  const baseOpts = EVUtils.chartDefaults;

  const $ = id => document.getElementById(id);

  /* ── Loader ─────────────────────────────────────────────── */
  function showLoader(show) {
    const overlay = $('loader-overlay');
    if (overlay) overlay.classList.toggle('hidden', !show);
  }

  /* ── Destroy safely ─────────────────────────────────────── */
  function destroyChart(key) {
    if (charts[key]) { charts[key].destroy(); delete charts[key]; }
  }

  /* ── Merge chart options ────────────────────────────────── */
  function mergeOpts(extra) {
    return {
      responsive: true,
      maintainAspectRatio: false,
      plugins: {
        ...baseOpts.plugins,
        ...(extra.plugins || {})
      },
      scales: extra.scales !== undefined ? extra.scales : baseOpts.scales,
      ...extra
    };
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 1: State Adoption (All States)
  ═══════════════════════════════════════════════════════════ */
  async function loadStateAdoptionChart(type = 'bar') {
    destroyChart('stateAdoption');
    const ctx = $('stateAdoptionChart');
    if (!ctx) return;

    try {
      const rawData = await EVApi.getStateWise();
      const sorted  = rawData.sort((a, b) => b.total_ev - a.total_ev);
      const labels  = sorted.map(d => d.state);
      const values  = sorted.map(d => d.total_ev);

      const isLine = type === 'line';

      charts.stateAdoption = new Chart(ctx, {
        type: isLine ? 'line' : 'bar',
        data: {
          labels,
          datasets: [{
            label: 'Total EV Registrations',
            data: values,
            backgroundColor: isLine ? C.greenAlpha : C.palette.map((_,i) => C.palette[i % 10] + 'CC'),
            borderColor:     isLine ? C.green       : C.palette,
            borderWidth: isLine ? 2.5 : 1.2,
            tension:     isLine ? 0.35 : 0,
            fill:        isLine,
            borderRadius: isLine ? 0 : 4,
            borderSkipped: false,
            pointRadius: isLine ? 3 : 0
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
              ticks: { color: '#64748b', font: { size: 10 }, maxRotation: 45 }
            },
            y: {
              grid: { color: 'rgba(0,0,0,.06)' },
              ticks: { color: '#64748b', font: { size: 11 }, callback: v => EVUtils.formatNumber(v) }
            }
          }
        })
      });
    } catch (err) {
      console.error('State adoption chart error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 2: Year Growth Line
  ═══════════════════════════════════════════════════════════ */
  async function loadYearGrowthChart() {
    destroyChart('yearGrowth');
    const ctx = $('yearGrowthChart');
    if (!ctx) return;

    try {
      const data   = await EVApi.getYearWise();
      const labels = data.map(d => d.year.toString());
      const values = data.map(d => d.total_ev);

      charts.yearGrowth = new Chart(ctx, {
        type: 'line',
        data: {
          labels,
          datasets: [{
            label: 'Total EVs',
            data: values,
            borderColor:     C.green,
            backgroundColor: C.greenAlpha,
            fill: true,
            tension: 0.42,
            pointBackgroundColor: C.green,
            pointRadius: 6,
            pointHoverRadius: 9,
            borderWidth: 2.5
          }]
        },
        options: mergeOpts({
          plugins: {
            legend: { display: false },
            tooltip: {
              ...baseOpts.plugins.tooltip,
              callbacks: { label: ctx => ' ' + EVUtils.formatNumber(ctx.parsed.y) + ' EVs' }
            }
          },
          scales: {
            x: { grid: { display: false }, ticks: { color: '#64748b' } },
            y: {
              grid: { color: 'rgba(0,0,0,.06)' },
              ticks: { color: '#64748b', callback: v => EVUtils.formatNumber(v) }
            }
          }
        })
      });
    } catch (err) {
      console.error('Year growth chart error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 3: YoY Growth Rate Bar
  ═══════════════════════════════════════════════════════════ */
  async function loadYoYChart() {
    destroyChart('yoyGrowth');
    const ctx = $('yoyGrowthChart');
    if (!ctx) return;

    try {
      const data     = await EVApi.getYearWise();
      const withGrowth = data.filter(d => d.yoy_pct > 0);
      const labels   = withGrowth.map(d => d.year.toString());
      const values   = withGrowth.map(d => d.yoy_pct);

      charts.yoyGrowth = new Chart(ctx, {
        type: 'bar',
        data: {
          labels,
          datasets: [{
            label: 'YoY Growth (%)',
            data: values,
            backgroundColor: values.map(v => v >= 100 ? C.green + 'CC' : C.amber + 'CC'),
            borderColor:     values.map(v => v >= 100 ? C.green       : C.amber),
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
              callbacks: { label: ctx => ` +${ctx.parsed.y}% growth` }
            }
          },
          scales: {
            x: { grid: { display: false }, ticks: { color: '#64748b' } },
            y: {
              grid: { color: 'rgba(0,0,0,.06)' },
              ticks: { color: '#64748b', callback: v => v + '%' }
            }
          }
        })
      });
    } catch (err) {
      console.error('YoY chart error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 4: 2W vs 4W Annual Line
  ═══════════════════════════════════════════════════════════ */
  async function loadTwFwLineChart() {
    destroyChart('twFwLine');
    const ctx = $('twFwLineChart');
    if (!ctx) return;

    try {
      const data   = await EVApi.getTwFwTrend();
      const labels = data.map(d => d.year.toString());
      const tw     = data.map(d => d.two_wheeler);
      const fw     = data.map(d => d.four_wheeler);
      const thr    = data.map(d => d.three_wheeler);

      charts.twFwLine = new Chart(ctx, {
        type: 'line',
        data: {
          labels,
          datasets: [
            {
              label: '2-Wheeler',
              data: tw,
              borderColor: C.green,
              backgroundColor: C.greenAlpha,
              fill: false, tension: 0.4,
              pointRadius: 5, borderWidth: 2.5
            },
            {
              label: '4-Wheeler',
              data: fw,
              borderColor: C.blue,
              backgroundColor: C.blueAlpha,
              fill: false, tension: 0.4,
              pointRadius: 5, borderWidth: 2.5
            },
            {
              label: '3-Wheeler',
              data: thr,
              borderColor: C.amber,
              backgroundColor: 'rgba(245,158,11,.12)',
              fill: false, tension: 0.4,
              pointRadius: 5, borderWidth: 2
            }
          ]
        },
        options: mergeOpts({
          plugins: {
            legend: {
              position: 'top',
              labels: { color: '#64748b', font: { size: 12 } }
            },
            tooltip: {
              ...baseOpts.plugins.tooltip,
              callbacks: { label: ctx => ` ${ctx.dataset.label}: ${EVUtils.formatNumber(ctx.parsed.y)}` }
            }
          },
          scales: {
            x: { grid: { display: false }, ticks: { color: '#64748b' } },
            y: {
              grid: { color: 'rgba(0,0,0,.06)' },
              ticks: { color: '#64748b', callback: v => EVUtils.formatNumber(v) }
            }
          }
        })
      });
    } catch (err) {
      console.error('2W/4W line chart error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 5: 2W vs 4W Stacked Bar (top 8 states)
  ═══════════════════════════════════════════════════════════ */
  async function loadTwFwStackedChart() {
    destroyChart('twFwStacked');
    const ctx = $('twFwStackedChart');
    if (!ctx) return;

    try {
      const rawData = await EVApi.getStateWise();
      const top8    = rawData.sort((a, b) => b.total_ev - a.total_ev).slice(0, 8);
      const labels  = top8.map(d => d.state.replace(' Pradesh', ' Pr.'));
      const tw      = top8.map(d => d.two_wheeler);
      const fw      = top8.map(d => d.four_wheeler);
      const thr     = top8.map(d => d.three_wheeler);

      charts.twFwStacked = new Chart(ctx, {
        type: 'bar',
        data: {
          labels,
          datasets: [
            { label: '2-Wheeler',   data: tw,  backgroundColor: C.green + 'D0',  borderRadius: 0 },
            { label: '3-Wheeler',   data: thr, backgroundColor: C.amber + 'D0',  borderRadius: 0 },
            { label: '4-Wheeler',   data: fw,  backgroundColor: C.blue  + 'D0',  borderRadius: 4 }
          ]
        },
        options: mergeOpts({
          plugins: {
            legend: {
              position: 'top',
              labels: { color: '#64748b', font: { size: 11 } }
            },
            tooltip: {
              ...baseOpts.plugins.tooltip,
              callbacks: { label: ctx => ` ${ctx.dataset.label}: ${EVUtils.formatNumber(ctx.parsed.y)}` }
            }
          },
          scales: {
            x: {
              stacked: true,
              grid: { display: false },
              ticks: { color: '#64748b', font: { size: 10 }, maxRotation: 35 }
            },
            y: {
              stacked: true,
              grid: { color: 'rgba(0,0,0,.06)' },
              ticks: { color: '#64748b', callback: v => EVUtils.formatNumber(v) }
            }
          }
        })
      });
    } catch (err) {
      console.error('2W/4W stacked error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 6: Top 10 States Horizontal Bar
  ═══════════════════════════════════════════════════════════ */
  async function loadTop10Chart() {
    destroyChart('top10');
    const ctx = $('top10Chart');
    if (!ctx) return;

    try {
      const data   = await EVApi.getTop10();
      const labels = data.map(d => d.state);
      const values = data.map(d => d.total_ev);
      const colors = data.map((_, i) => C.palette[i % 10] + 'CC');

      charts.top10 = new Chart(ctx, {
        type: 'bar',
        data: {
          labels,
          datasets: [{
            label: 'Total EV Registrations',
            data: values,
            backgroundColor: colors,
            borderColor: C.palette,
            borderWidth: 1.5,
            borderRadius: 5,
            borderSkipped: false
          }]
        },
        options: mergeOpts({
          indexAxis: 'y',
          plugins: {
            legend: { display: false },
            tooltip: {
              ...baseOpts.plugins.tooltip,
              callbacks: { label: ctx => ' ' + EVUtils.formatNumber(ctx.parsed.x) + ' EVs' }
            }
          },
          scales: {
            x: {
              grid: { color: 'rgba(0,0,0,.06)' },
              ticks: { color: '#64748b', callback: v => EVUtils.formatNumber(v) }
            },
            y: {
              grid: { display: false },
              ticks: { color: '#64748b', font: { size: 11 } }
            }
          }
        })
      });

      // Render table
      renderTop10Table(data);
    } catch (err) {
      console.error('Top 10 chart error:', err);
    }
  }

  function renderTop10Table(data) {
    const tbody = $('top10-table-body');
    if (!tbody) return;
    tbody.innerHTML = data.map((row, i) => {
      const rankClass = i === 0 ? 'gold' : i === 1 ? 'silver' : i === 2 ? 'bronze' : '';
      const growthDir = parseFloat(row.yoy_growth) >= 0;
      const growthStr = `<span class="growth-badge ${growthDir ? 'up' : 'down'}">
        <i class="fas fa-arrow-${growthDir ? 'up' : 'down'}"></i> ${Math.abs(row.yoy_growth)}%
      </span>`;
      return `
        <tr>
          <td><span class="rank-badge ${rankClass}">${row.rank}</span></td>
          <td><strong>${row.state}</strong></td>
          <td>${EVUtils.formatNumber(row.total_ev)}</td>
          <td>${row.share_pct}%</td>
          <td>${growthStr}</td>
        </tr>`;
    }).join('');
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 7: Charging Stations per State
  ═══════════════════════════════════════════════════════════ */
  async function loadChargingStateChart() {
    destroyChart('chargingState');
    const ctx = $('chargingStateChart');
    if (!ctx) return;

    try {
      const data  = await EVApi.getChargingStations();
      const top10 = data.by_state.slice(0, 10);
      const labels = top10.map(d => d.state.replace(' Pradesh', ' Pr.'));
      const values = top10.map(d => d.count);

      charts.chargingState = new Chart(ctx, {
        type: 'bar',
        data: {
          labels,
          datasets: [{
            label: 'Charging Stations',
            data: values,
            backgroundColor: C.teal + 'CC',
            borderColor:     C.teal,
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
      console.error('Charging state chart error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 8: Charging Type Doughnut
  ═══════════════════════════════════════════════════════════ */
  async function loadChargingTypePie() {
    destroyChart('chargingType');
    const ctx = $('chargingTypePie');
    if (!ctx) return;

    try {
      const data   = await EVApi.getChargingStations();
      const labels = data.by_type.map(d => d.type);
      const values = data.by_type.map(d => d.count);

      charts.chargingType = new Chart(ctx, {
        type: 'doughnut',
        data: {
          labels,
          datasets: [{
            data: values,
            backgroundColor: [C.teal, C.green, C.blue, C.amber, C.purple],
            borderWidth: 2,
            borderColor: '#ffffff',
            hoverOffset: 8
          }]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          cutout: '60%',
          plugins: {
            legend: {
              position: 'bottom',
              labels: {
                font: { family: "'Segoe UI', system-ui, sans-serif", size: 11 },
                color: '#64748b',
                padding: 12
              }
            },
            tooltip: {
              ...baseOpts.plugins.tooltip,
              callbacks: {
                label: ctx => ` ${ctx.label}: ${ctx.parsed.toLocaleString('en-IN')} stations`
              }
            }
          }
        }
      });
    } catch (err) {
      console.error('Charging type pie error:', err);
    }
  }

  /* ── Chart type toggle (State Adoption) ───────────────── */
  function initChartToggle() {
    document.querySelectorAll('.chart-btn[data-chart]').forEach(btn => {
      btn.addEventListener('click', () => {
        const group = btn.dataset.chart;
        document.querySelectorAll(`.chart-btn[data-chart="${group}"]`).forEach(b => b.classList.remove('active'));
        btn.classList.add('active');
        if (group === 'stateAdoptionChart') loadStateAdoptionChart(btn.dataset.type);
      });
    });
  }

  /* ── Refresh ─────────────────────────────────────────── */
  function initRefresh() {
    const btn = $('refresh-btn');
    if (btn) {
      btn.addEventListener('click', () => {
        btn.innerHTML = '<i class="fas fa-sync-alt fa-spin"></i> Refreshing';
        btn.disabled = true;
        loadAllCharts().finally(() => {
          btn.innerHTML = '<i class="fas fa-sync-alt"></i> Refresh';
          btn.disabled = false;
        });
      });
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 9: Brand Analysis — Bar + Pie
  ═══════════════════════════════════════════════════════════ */
  async function loadBrandCharts(categoryFilter = '') {
    destroyChart('brandBar');
    destroyChart('brandPie');
    const ctxBar = $('brandBarChart');
    const ctxPie = $('brandPieChart');
    if (!ctxBar && !ctxPie) return;

    try {
      const data = await EVApi.getBrandAnalysis({ category: categoryFilter || undefined, limit: 10 });
      if (!data || !data.length) return;

      const labels    = data.map(d => d.brand);
      const values    = data.map(d => d.total_ev);
      const shares    = data.map(d => d.market_share);

      if (ctxBar) {
        charts.brandBar = new Chart(ctxBar, {
          type: 'bar',
          data: {
            labels,
            datasets: [{
              label: 'Total Registrations',
              data: values,
              backgroundColor: C.palette.map(c => c + 'CC'),
              borderColor:     C.palette,
              borderWidth: 1.5,
              borderRadius: 5,
              borderSkipped: false,
            }]
          },
          options: mergeOpts({
            indexAxis: 'y',
            plugins: {
              legend: { display: false },
              tooltip: {
                ...baseOpts.plugins.tooltip,
                callbacks: {
                  label: ctx => ` ${EVUtils.formatNumber(ctx.parsed.x)} EVs (${shares[ctx.dataIndex]}%)`
                }
              }
            },
            scales: {
              x: { grid: { color: 'rgba(0,0,0,.06)' }, ticks: { color: '#64748b', callback: v => EVUtils.formatNumber(v) } },
              y: { grid: { display: false }, ticks: { color: '#64748b', font: { size: 11 } } }
            }
          })
        });
      }

      if (ctxPie) {
        charts.brandPie = new Chart(ctxPie, {
          type: 'doughnut',
          data: {
            labels,
            datasets: [{
              data: shares,
              backgroundColor: C.palette,
              borderWidth: 2,
              borderColor: '#ffffff',
              hoverOffset: 8
            }]
          },
          options: {
            responsive: true,
            maintainAspectRatio: false,
            cutout: '62%',
            plugins: {
              legend: {
                position: 'bottom',
                labels: { font: { size: 11 }, color: '#64748b', padding: 10 }
              },
              tooltip: {
                ...baseOpts.plugins.tooltip,
                callbacks: { label: ctx => ` ${ctx.label}: ${ctx.parsed}%` }
              }
            }
          }
        });
      }
    } catch (err) {
      console.error('Brand charts error:', err);
    }
  }

  /* ═══════════════════════════════════════════════════════════
     CHART 10: Prediction — Line with confidence band
  ═══════════════════════════════════════════════════════════ */
  async function loadPredictionChart(horizon = 3) {
    destroyChart('prediction');
    const ctx = $('predictionChart');
    const statsEl = $('prediction-stats');
    if (!ctx) return;

    try {
      const res = await EVApi.getPrediction({ horizon: parseInt(horizon) });
      const { historical = [], projected = [], r_squared = 0, trend_slope = 0 } = res;

      const histLabels  = historical.map(d => d.year.toString());
      const projLabels  = projected.map(d => d.year.toString() + ' ★');
      const allLabels   = [...histLabels, ...projLabels];

      const actualData  = [...historical.map(d => d.actual),  ...Array(projected.length).fill(null)];
      const fittedData  = [...historical.map(d => d.fitted),  ...projected.map(d => d.projected)];
      const lowerData   = [...Array(historical.length).fill(null), ...projected.map(d => d.lower_bound)];
      const upperData   = [...Array(historical.length).fill(null), ...projected.map(d => d.upper_bound)];

      charts.prediction = new Chart(ctx, {
        type: 'line',
        data: {
          labels: allLabels,
          datasets: [
            {
              label: 'Actual Registrations',
              data: actualData,
              borderColor: C.green,
              backgroundColor: 'transparent',
              pointBackgroundColor: C.green,
              pointRadius: 6,
              pointHoverRadius: 9,
              borderWidth: 2.5,
              tension: 0.3,
              spanGaps: false,
            },
            {
              label: 'Trend / Forecast',
              data: fittedData,
              borderColor: C.blue,
              backgroundColor: 'transparent',
              borderDash: [6, 4],
              pointBackgroundColor: C.blue,
              pointRadius: ctx => ctx.dataIndex >= historical.length ? 7 : 3,
              pointStyle: ctx => ctx.dataIndex >= historical.length ? 'star' : 'circle',
              borderWidth: 2,
              tension: 0.3,
              spanGaps: true,
            },
            {
              label: 'Upper Bound (95%)',
              data: upperData,
              borderColor: 'rgba(59,130,246,.25)',
              backgroundColor: 'rgba(59,130,246,.08)',
              borderWidth: 1,
              fill: '+1',
              tension: 0.3,
              pointRadius: 0,
              spanGaps: false,
            },
            {
              label: 'Lower Bound (95%)',
              data: lowerData,
              borderColor: 'rgba(59,130,246,.25)',
              backgroundColor: 'transparent',
              borderWidth: 1,
              fill: false,
              tension: 0.3,
              pointRadius: 0,
              spanGaps: false,
            },
          ]
        },
        options: mergeOpts({
          plugins: {
            legend: {
              position: 'top',
              labels: { color: '#64748b', font: { size: 12 }, filter: item => item.text !== 'Lower Bound (95%)' }
            },
            tooltip: {
              ...baseOpts.plugins.tooltip,
              callbacks: { label: ctx => ctx.parsed.y !== null ? ` ${ctx.dataset.label}: ${EVUtils.formatNumber(ctx.parsed.y)}` : '' }
            }
          },
          scales: {
            x: { grid: { display: false }, ticks: { color: '#64748b', font: { size: 11 } } },
            y: {
              grid: { color: 'rgba(0,0,0,.06)' },
              ticks: { color: '#64748b', callback: v => EVUtils.formatNumber(v) }
            }
          }
        })
      });

      // Stats summary
      if (statsEl) {
        const nextYear = projected[0];
        statsEl.innerHTML = `
          <div class="pred-stat"><span>Model</span><strong>Linear Regression</strong></div>
          <div class="pred-stat"><span>R² Score</span><strong>${(r_squared * 100).toFixed(1)}%</strong></div>
          <div class="pred-stat"><span>Annual Trend</span><strong>+${EVUtils.formatNumber(Math.round(trend_slope))} EVs/yr</strong></div>
          ${nextYear ? `<div class="pred-stat"><span>${nextYear.year} Forecast</span><strong>${EVUtils.formatNumber(nextYear.projected)}</strong></div>` : ''}
        `;
      }
    } catch (err) {
      console.error('Prediction chart error:', err);
    }
  }

  /* ── Brand category filter ───────────────────────────────── */
  function initBrandFilter() {
    const sel = $('brand-category-filter');
    if (sel) {
      sel.addEventListener('change', () => loadBrandCharts(sel.value));
    }
  }

  /* ── Prediction horizon selector ─────────────────────────── */
  function initPredictionControls() {
    const btn = $('update-prediction-btn');
    if (btn) {
      btn.addEventListener('click', () => {
        const horizon = $('prediction-horizon');
        loadPredictionChart(horizon ? horizon.value : 3);
      });
    }
  }

  /* ═══════════════════════════════════════════════════════════
     LOAD ALL
  ═══════════════════════════════════════════════════════════ */
  async function loadAllCharts() {
    showLoader(true);
    try {
      await Promise.all([
        loadStateAdoptionChart(),
        loadYearGrowthChart(),
        loadYoYChart(),
        loadTwFwLineChart(),
        loadTwFwStackedChart(),
        loadTop10Chart(),
        loadChargingStateChart(),
        loadChargingTypePie(),
        loadBrandCharts(),
        loadPredictionChart(3),
      ]);
    } catch (err) {
      console.error('Analysis load error:', err);
    } finally {
      showLoader(false);
    }
  }

  /* ── Bootstrap ──────────────────────────────────────────── */
  document.addEventListener('DOMContentLoaded', async () => {
    await EVApi.init();
    initChartToggle();
    initRefresh();
    initBrandFilter();
    initPredictionControls();
    await loadAllCharts();
  });

})();
