/**
 * main.js — Global JavaScript for EV Adoption Analysis System
 * Handles: Navbar scroll, hamburger menu, counter animation,
 *          scroll-reveal, dashboard sidebar toggle
 */

(function () {
  'use strict';

  /* ── Navbar scroll effect ─────────────────────────────── */
  const navbar = document.getElementById('navbar');
  if (navbar) {
    window.addEventListener('scroll', () => {
      navbar.classList.toggle('scrolled', window.scrollY > 10);
    });
  }

  /* ── Hamburger / mobile nav ───────────────────────────── */
  const hamburger = document.getElementById('hamburger');
  const navLinks  = document.getElementById('nav-links');
  if (hamburger && navLinks) {
    hamburger.addEventListener('click', () => {
      hamburger.classList.toggle('open');
      navLinks.classList.toggle('open');
    });
    // Close on nav link click
    navLinks.querySelectorAll('a').forEach(link => {
      link.addEventListener('click', () => {
        hamburger.classList.remove('open');
        navLinks.classList.remove('open');
      });
    });
  }

  /* ── Sidebar toggle (dashboard pages) ────────────────── */
  const sidebarToggleBtn = document.getElementById('sidebar-toggle');
  const sidebar           = document.getElementById('sidebar');
  const wrapper           = document.getElementById('dashboard-wrapper');

  // Inject overlay element if on a dashboard page
  if (sidebar) {
    const overlay = document.createElement('div');
    overlay.className = 'sidebar-overlay';
    overlay.id = 'sidebar-overlay';
    document.body.appendChild(overlay);

    const isMobile = () => window.innerWidth <= 768;

    const openSidebar = () => {
      if (isMobile()) {
        sidebar.classList.add('mobile-open');
        overlay.classList.add('show');
      } else {
        sidebar.classList.remove('collapsed');
        wrapper && wrapper.classList.remove('sidebar-collapsed');
      }
    };

    const closeSidebar = () => {
      if (isMobile()) {
        sidebar.classList.remove('mobile-open');
        overlay.classList.remove('show');
      } else {
        sidebar.classList.add('collapsed');
        wrapper && wrapper.classList.add('sidebar-collapsed');
      }
    };

    if (sidebarToggleBtn) {
      sidebarToggleBtn.addEventListener('click', () => {
        if (isMobile()) {
          sidebar.classList.contains('mobile-open') ? closeSidebar() : openSidebar();
        } else {
          sidebar.classList.contains('collapsed') ? openSidebar() : closeSidebar();
        }
      });
    }

    overlay.addEventListener('click', closeSidebar);

    // On resize: reset state
    window.addEventListener('resize', () => {
      if (!isMobile()) {
        sidebar.classList.remove('mobile-open');
        overlay.classList.remove('show');
        sidebar.classList.remove('collapsed');
        wrapper && wrapper.classList.remove('sidebar-collapsed');
      }
    });
  }

  /* ── Counter animation (hero stats) ─────────────────── */
  function animateCounter(el, target, duration = 1800) {
    const isLarge = target >= 1000;
    let start = 0;
    const step = Math.ceil(target / (duration / 16));
    const timer = setInterval(() => {
      start = Math.min(start + step, target);
      if (isLarge) {
        el.textContent = (start >= 1000000)
          ? (start / 1000000).toFixed(1) + 'M'
          : (start >= 1000)
            ? (start / 1000).toFixed(0) + 'K'
            : start.toLocaleString('en-IN');
      } else {
        el.textContent = start.toLocaleString('en-IN');
      }
      if (start >= target) clearInterval(timer);
    }, 16);
  }

  function initCounters() {
    document.querySelectorAll('.mini-num[data-target]').forEach(el => {
      const target = parseInt(el.dataset.target, 10);
      if (!isNaN(target)) animateCounter(el, target);
    });
  }

  /* ── Scroll-reveal (IntersectionObserver) ────────────── */
  function initScrollReveal() {
    const items = document.querySelectorAll(
      '.feature-card, .highlight-block, .about-stat, .objective-card, .tech-category, .animate-fade-up'
    );
    if (!items.length) return;

    const observer = new IntersectionObserver((entries) => {
      entries.forEach((entry, i) => {
        if (entry.isIntersecting) {
          setTimeout(() => {
            entry.target.classList.add('visible');
            entry.target.style.opacity = '1';
            entry.target.style.transform = 'translateY(0)';
          }, i * 80);
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.12 });

    items.forEach(el => {
      el.style.opacity = '0';
      el.style.transform = 'translateY(28px)';
      el.style.transition = 'opacity .55s ease, transform .55s ease';
      observer.observe(el);
    });
  }

  /* ── Hero counter trigger when visible ──────────────── */
  function initHeroCounters() {
    const heroVisual = document.querySelector('.hero-visual');
    if (!heroVisual) return;
    const obs = new IntersectionObserver((entries) => {
      if (entries[0].isIntersecting) {
        initCounters();
        obs.disconnect();
      }
    }, { threshold: 0.3 });
    obs.observe(heroVisual);
  }

  /* ── KPI number format helper (used by other scripts) ── */
  window.EVUtils = {
    /**
     * Format a number for KPI display
     * @param {number} n
     * @returns {string}
     */
    formatNumber(n) {
      if (n === undefined || n === null) return '—';
      if (n >= 10000000) return (n / 10000000).toFixed(2) + ' Cr';
      if (n >= 100000)   return (n / 100000).toFixed(1) + ' L';
      if (n >= 1000)     return (n / 1000).toFixed(1) + 'K';
      return n.toLocaleString('en-IN');
    },

    /**
     * Animate a KPI value from 0 to target
     */
    animateKPI(elId, target, formatter) {
      const el = document.getElementById(elId);
      if (!el) return;
      const fmt = formatter || this.formatNumber;
      let current = 0;
      const steps = 60;
      const increment = target / steps;
      let frame = 0;
      const timer = setInterval(() => {
        frame++;
        current = Math.min(current + increment, target);
        el.textContent = fmt(Math.round(current));
        if (frame >= steps) {
          el.textContent = fmt(target);
          clearInterval(timer);
        }
      }, 24);
    },

    /**
     * Common Chart.js default options
     */
    chartDefaults: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: {
        legend: {
          labels: {
            font: { family: "'Segoe UI', system-ui, sans-serif", size: 12 },
            color: '#64748b'
          }
        },
        tooltip: {
          backgroundColor: '#0f172a',
          titleColor: '#f8fafc',
          bodyColor: '#cbd5e1',
          padding: 12,
          cornerRadius: 8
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
    },

    /**
     * EV brand colour palette for charts
     */
    chartColors: {
      green:      '#22c55e',
      greenAlpha: 'rgba(34,197,94,.18)',
      navy:       '#1e3a5f',
      blue:       '#3b82f6',
      blueAlpha:  'rgba(59,130,246,.18)',
      amber:      '#f59e0b',
      red:        '#ef4444',
      purple:     '#8b5cf6',
      teal:       '#14b8a6',
      pink:       '#ec4899',
      palette: [
        '#22c55e','#3b82f6','#f59e0b','#ef4444','#8b5cf6',
        '#14b8a6','#ec4899','#f97316','#06b6d4','#84cc16'
      ]
    }
  };

  /* ── Init ──────────────────────────────────────────────── */
  document.addEventListener('DOMContentLoaded', () => {
    initScrollReveal();
    initHeroCounters();
  });

})();
