(function (global) {
  const MODE_KEY = 'finwise_theme_mode';
  const LEGACY_THEME_KEY = 'theme';
  const LEGACY_FW_KEY = 'finwise_theme';

  let systemMediaQuery = null;
  let systemChangeListener = null;

  function normalizeMode(value) {
    if (value === 'dark' || value === 'light' || value === 'system') {
      return value;
    }
    return null;
  }

  // Strictly defaults to 'light' on first visit when no explicit preference exists
  function getThemeMode() {
    try {
      const saved =
        normalizeMode(localStorage.getItem(MODE_KEY)) ||
        normalizeMode(localStorage.getItem(LEGACY_THEME_KEY)) ||
        normalizeMode(localStorage.getItem(LEGACY_FW_KEY));
      if (saved) return saved;
    } catch (_) {}
    return 'light';
  }

  function getSystemPrefersDark() {
    return (
      typeof global.matchMedia === 'function' &&
      global.matchMedia('(prefers-color-scheme: dark)').matches
    );
  }

  function resolveTheme(mode) {
    const activeMode = normalizeMode(mode) || getThemeMode();
    if (activeMode === 'dark') return 'dark';
    if (activeMode === 'light') return 'light';
    return getSystemPrefersDark() ? 'dark' : 'light';
  }

  function isDark() {
    return resolveTheme(getThemeMode()) === 'dark';
  }

  function detachSystemListener() {
    if (!systemMediaQuery || !systemChangeListener) return;
    try {
      if (typeof systemMediaQuery.removeEventListener === 'function') {
        systemMediaQuery.removeEventListener('change', systemChangeListener);
      } else if (typeof systemMediaQuery.removeListener === 'function') {
        systemMediaQuery.removeListener(systemChangeListener);
      }
    } catch (_) {}
    systemMediaQuery = null;
    systemChangeListener = null;
  }

  function attachSystemListener() {
    detachSystemListener();
    if (typeof global.matchMedia !== 'function') return;
    systemMediaQuery = global.matchMedia('(prefers-color-scheme: dark)');
    systemChangeListener = () => {
      if (getThemeMode() === 'system') {
        applyWithOptionalTransition('system');
      }
    };
    try {
      if (typeof systemMediaQuery.addEventListener === 'function') {
        systemMediaQuery.addEventListener('change', systemChangeListener);
      } else if (typeof systemMediaQuery.addListener === 'function') {
        systemMediaQuery.addListener(systemChangeListener);
      }
    } catch (_) {}
  }

  function applyResolvedTheme(mode) {
    const activeMode = normalizeMode(mode) || getThemeMode();
    const resolved = resolveTheme(activeMode);
    const dark = resolved === 'dark';
    const root = document.documentElement;

    if (dark) {
      root.classList.add('dark');
      root.setAttribute('data-theme', 'dark');
    } else {
      root.classList.remove('dark');
      root.setAttribute('data-theme', 'light');
    }
    root.setAttribute('data-theme-mode', activeMode);

    // Sync mobile Safari / Chrome browser chrome status bar color
    try {
      let meta = document.querySelector('meta[name="theme-color"]');
      if (!meta && document.head) {
        meta = document.createElement('meta');
        meta.setAttribute('name', 'theme-color');
        document.head.appendChild(meta);
      }
      if (meta) {
        meta.setAttribute('content', dark ? '#0b0c10' : '#faf8ff');
      }
    } catch (_) {}

    if (activeMode === 'system') {
      attachSystemListener();
    } else {
      detachSystemListener();
    }

    syncThemeControls(dark, activeMode);
    return resolved;
  }

  function persistMode(mode) {
    const normalized = normalizeMode(mode) || 'light';
    try {
      localStorage.setItem(MODE_KEY, normalized);
      localStorage.setItem(LEGACY_THEME_KEY, normalized);
      localStorage.setItem(LEGACY_FW_KEY, normalized);
    } catch (_) {}
    return normalized;
  }

  function resolveOriginCoords(evt) {
    const e = (evt && typeof evt === 'object') ? evt : global.event;
    if (
      e &&
      typeof e.clientX === 'number' &&
      typeof e.clientY === 'number' &&
      (e.clientX !== 0 || e.clientY !== 0)
    ) {
      return { x: e.clientX, y: e.clientY };
    }
    const target =
      (e && (e.currentTarget || e.target)) ||
      document.querySelector('[data-theme-toggle]');
    if (target && typeof target.getBoundingClientRect === 'function') {
      const rect = target.getBoundingClientRect();
      if (rect.width > 0 || rect.height > 0) {
        return { x: rect.left + rect.width / 2, y: rect.top + rect.height / 2 };
      }
    }
    return { x: Math.max(0, global.innerWidth - 48), y: 48 };
  }

  async function applyWithOptionalTransition(nextMode, evt) {
    const root = document.documentElement;
    const prevResolved = root.classList.contains('dark') ? 'dark' : 'light';
    const nextResolved = resolveTheme(nextMode);
    const prefersReducedMotion =
      typeof global.matchMedia === 'function' &&
      global.matchMedia('(prefers-reduced-motion: reduce)').matches;

    if (
      prevResolved !== nextResolved &&
      typeof document.startViewTransition === 'function'
    ) {
      const { x, y } = resolveOriginCoords(evt);
      const endRadius = Math.hypot(
        Math.max(x, global.innerWidth - x),
        Math.max(y, global.innerHeight - y)
      );

      // Pause element-level CSS color transitions during snapshot capture so
      // ::view-transition-new(root) captures the final new theme colors cleanly
      // instead of the t=0ms intermediate state.
      root.classList.add('fw-theme-transitioning');

      let transition;
      try {
        transition = document.startViewTransition(() => {
          const saved = persistMode(nextMode);
          applyResolvedTheme(saved);
          // Flush style recalculation before the browser takes the new snapshot
          void root.offsetWidth;
        });
      } catch (_) {
        root.classList.remove('fw-theme-transitioning');
        const saved = persistMode(nextMode);
        applyResolvedTheme(saved);
        return saved;
      }

      if (transition && transition.finished && typeof transition.finished.finally === 'function') {
        transition.finished.finally(() => {
          root.classList.remove('fw-theme-transitioning');
        }).catch(() => {});
      } else {
        setTimeout(() => root.classList.remove('fw-theme-transitioning'), 500);
      }

      try {
        await transition.ready;
        if (prefersReducedMotion) {
          // Gentle opacity fade (no spatial motion) when OS Reduce Motion is enabled
          root.animate(
            { opacity: [0, 1] },
            {
              duration: 240,
              easing: 'ease-out',
              pseudoElement: '::view-transition-new(root)'
            }
          );
        } else {
          root.animate(
            {
              clipPath: [
                `circle(0px at ${x}px ${y}px)`,
                `circle(${endRadius}px at ${x}px ${y}px)`
              ]
            },
            {
              duration: 450,
              easing: 'cubic-bezier(0.22, 1, 0.36, 1)',
              pseudoElement: '::view-transition-new(root)'
            }
          );
        }
      } catch (_) {
        root.classList.remove('fw-theme-transitioning');
      }

      return nextMode;
    }

    const saved = persistMode(nextMode);
    applyResolvedTheme(saved);
    return saved;
  }

  function setThemeMode(mode, evt) {
    const normalized = normalizeMode(mode) || 'light';
    return applyWithOptionalTransition(normalized, evt);
  }

  // Header Sun/Moon button: simple one-tap toggle between 'light' and 'dark' based on resolved theme
  function toggleTheme(evt) {
    const next = isDark() ? 'light' : 'dark';
    return applyWithOptionalTransition(next, evt);
  }

  function ensureDualIcons(btn) {
    if (btn.dataset.fwDualIconsReady === '1') return;
    btn.dataset.fwDualIconsReady = '1';
    btn.innerHTML =
      '<span class="material-symbols-outlined fw-theme-icon fw-theme-icon-sun text-[19px]" aria-hidden="true">light_mode</span>' +
      '<span class="material-symbols-outlined fw-theme-icon fw-theme-icon-moon text-[19px]" aria-hidden="true">dark_mode</span>';
  }

  function syncThemeControls(resolvedDark, activeMode) {
    const mode = normalizeMode(activeMode) || getThemeMode();
    const dark = typeof resolvedDark === 'boolean' ? resolvedDark : resolveTheme(mode) === 'dark';

    document.querySelectorAll('[data-theme-toggle]').forEach((btn) => {
      ensureDualIcons(btn);
      btn.setAttribute('aria-pressed', String(dark));
      btn.setAttribute('title', dark ? 'Switch to Soft Light Mode' : 'Switch to Soft Dark Mode');
    });

    // Sync 3-option segmented control (Light | Dark | System) in Profile -> Appearance
    document.querySelectorAll('[data-theme-mode-option]').forEach((btn) => {
      const opt = btn.getAttribute('data-theme-mode-option');
      const selected = opt === mode;
      btn.setAttribute('aria-pressed', String(selected));
      if (selected) {
        btn.classList.add('fw-theme-seg-active');
        btn.classList.remove('fw-theme-seg-idle');
      } else {
        btn.classList.remove('fw-theme-seg-active');
        btn.classList.add('fw-theme-seg-idle');
      }
    });

    const hintEl = document.getElementById('appearance-mode-hint');
    if (hintEl) {
      if (mode === 'system') {
        hintEl.textContent = `Following device appearance (${dark ? 'Dark' : 'Light'})`;
      } else if (mode === 'dark') {
        hintEl.textContent = 'Obsidian graphite dark theme';
      } else {
        hintEl.textContent = 'Crisp soft-light appearance';
      }
    }

    const profileSwitch = document.getElementById('pref-dark-mode-toggle');
    if (profileSwitch) {
      profileSwitch.checked = dark;
    }
  }

  // Apply immediately before first paint to avoid flash
  applyResolvedTheme(getThemeMode());

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', () => syncThemeControls());
  } else {
    syncThemeControls();
  }

  global.addEventListener('storage', (e) => {
    if (e.key === MODE_KEY || e.key === LEGACY_THEME_KEY || e.key === LEGACY_FW_KEY) {
      applyResolvedTheme(getThemeMode());
    }
  });

  // Clean up OS media query listener on page unload
  global.addEventListener('pagehide', detachSystemListener);
  global.addEventListener('beforeunload', detachSystemListener);

  global.FinWiseTheme = {
    getTheme: () => resolveTheme(getThemeMode()),
    getThemeMode,
    getResolvedTheme: () => resolveTheme(getThemeMode()),
    isDark,
    setTheme: setThemeMode,
    setThemeMode,
    toggleTheme,
    toggle: toggleTheme,
    syncThemeButtons: syncThemeControls,
    cleanup: detachSystemListener
  };
})(window);
