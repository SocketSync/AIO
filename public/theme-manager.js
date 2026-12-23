(function (global) {
  const THEME_KEY = 'theme';
  const LEGACY_THEME_KEY = 'finwise_theme';

  function getTheme() {
    try {
      const saved = localStorage.getItem(THEME_KEY) || localStorage.getItem(LEGACY_THEME_KEY);
      if (saved === 'dark' || saved === 'light') return saved;
    } catch (_) {}
    // Default strictly to light mode when no explicit preference is saved (ignore OS prefers-color-scheme)
    return 'light';
  }

  function applyTheme(theme) {
    const isDark = theme === 'dark';
    const root = document.documentElement;
    if (isDark) {
      root.classList.add('dark');
      root.setAttribute('data-theme', 'dark');
    } else {
      root.classList.remove('dark');
      root.setAttribute('data-theme', 'light');
    }
    syncThemeButtons(isDark);
  }

  function setTheme(theme) {
    const normalized = theme === 'dark' ? 'dark' : 'light';
    try {
      localStorage.setItem(THEME_KEY, normalized);
      localStorage.setItem(LEGACY_THEME_KEY, normalized);
    } catch (_) {}
    applyTheme(normalized);
    return normalized;
  }

  function resolveOriginCoords(evt) {
    const e = evt || global.event;
    if (e && typeof e.clientX === 'number' && typeof e.clientY === 'number' && (e.clientX !== 0 || e.clientY !== 0)) {
      return { x: e.clientX, y: e.clientY };
    }
    const target = (e && e.currentTarget) || document.querySelector('[data-theme-toggle]');
    if (target && typeof target.getBoundingClientRect === 'function') {
      const rect = target.getBoundingClientRect();
      return { x: rect.left + rect.width / 2, y: rect.top + rect.height / 2 };
    }
    return { x: Math.max(0, global.innerWidth - 48), y: 48 };
  }

  function toggleTheme(evt) {
    const next = getTheme() === 'dark' ? 'light' : 'dark';
    const prefersReducedMotion =
      typeof global.matchMedia === 'function' &&
      global.matchMedia('(prefers-reduced-motion: reduce)').matches;

    if (!prefersReducedMotion && typeof document.startViewTransition === 'function') {
      const { x, y } = resolveOriginCoords(evt);
      const maxRadius = Math.hypot(
        Math.max(x, global.innerWidth - x),
        Math.max(y, global.innerHeight - y)
      );

      const transition = document.startViewTransition(() => {
        setTheme(next);
      });

      transition.ready.then(() => {
        document.documentElement.animate(
          {
            clipPath: [
              `circle(0px at ${x}px ${y}px)`,
              `circle(${maxRadius}px at ${x}px ${y}px)`
            ]
          },
          {
            duration: 400,
            easing: 'cubic-bezier(0.22, 1, 0.36, 1)',
            pseudoElement: '::view-transition-new(root)'
          }
        );
      }).catch(() => {});

      return next;
    }

    return setTheme(next);
  }

  function ensureDualIcons(btn) {
    if (btn.dataset.fwDualIconsReady === '1') return;
    btn.dataset.fwDualIconsReady = '1';
    btn.innerHTML =
      '<span class="material-symbols-outlined fw-theme-icon fw-theme-icon-sun text-[19px]" aria-hidden="true">light_mode</span>' +
      '<span class="material-symbols-outlined fw-theme-icon fw-theme-icon-moon text-[19px]" aria-hidden="true">dark_mode</span>';
  }

  function syncThemeButtons(isDark) {
    const dark = typeof isDark === 'boolean' ? isDark : getTheme() === 'dark';
    document.querySelectorAll('[data-theme-toggle]').forEach((btn) => {
      ensureDualIcons(btn);
      btn.setAttribute('aria-pressed', String(dark));
      btn.setAttribute('title', dark ? 'Switch to Soft Light Mode' : 'Switch to Soft Dark Mode');
    });
    const profileSwitch = document.getElementById('pref-dark-mode-toggle');
    if (profileSwitch) {
      profileSwitch.checked = dark;
    }
  }

  // Apply immediately before first paint to avoid white flash
  applyTheme(getTheme());

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', () => syncThemeButtons());
  } else {
    syncThemeButtons();
  }

  global.addEventListener('storage', (e) => {
    if (e.key === THEME_KEY || e.key === LEGACY_THEME_KEY) {
      applyTheme(getTheme());
    }
  });

  global.FinWiseTheme = {
    getTheme,
    setTheme,
    toggleTheme,
    syncThemeButtons
  };
})(window);
