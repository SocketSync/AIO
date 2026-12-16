(function (global) {
  const THEME_KEY = 'finwise_theme';

  function getTheme() {
    try {
      const saved = localStorage.getItem(THEME_KEY);
      if (saved === 'dark' || saved === 'light') return saved;
    } catch (_) {}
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
    } catch (_) {}
    applyTheme(normalized);
    return normalized;
  }

  function toggleTheme() {
    const next = getTheme() === 'dark' ? 'light' : 'dark';
    return setTheme(next);
  }

  function syncThemeButtons(isDark) {
    const dark = typeof isDark === 'boolean' ? isDark : getTheme() === 'dark';
    document.querySelectorAll('[data-theme-toggle]').forEach((btn) => {
      const icon = btn.querySelector('[data-theme-icon]');
      const label = btn.querySelector('[data-theme-label]');
      if (icon) icon.textContent = dark ? 'light_mode' : 'dark_mode';
      if (label) label.textContent = dark ? 'Light' : 'Dark';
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
    if (e.key === THEME_KEY) {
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
