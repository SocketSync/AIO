// FinWise centralized currency formatting utility (AIO-127)
(function (global) {
  const SUPPORTED_CURRENCIES = ['RM', 'USD', 'SGD', 'EUR', 'GBP'];
  const DEFAULT_CURRENCY = 'RM';

  function normalizeCurrency(code) {
    const upper = String(code || '').trim().toUpperCase();
    return SUPPORTED_CURRENCIES.includes(upper) ? upper : DEFAULT_CURRENCY;
  }

  function getActiveCurrency() {
    try {
      return normalizeCurrency(localStorage.getItem('finwise_currency'));
    } catch (_) {
      return DEFAULT_CURRENCY;
    }
  }

  function setActiveCurrency(code) {
    const normalized = normalizeCurrency(code);
    try {
      localStorage.setItem('finwise_currency', normalized);
    } catch (_) {}
    return normalized;
  }

  function formatCurrency(amount, currencyOverride, decimals = 2) {
    const num = Number(amount);
    const safe = Number.isFinite(num) ? num : 0;
    const code = currencyOverride ? normalizeCurrency(currencyOverride) : getActiveCurrency();
    return `${code} ${safe.toLocaleString('en-US', {
      minimumFractionDigits: decimals,
      maximumFractionDigits: decimals,
    })}`;
  }

  global.FinWiseCurrency = {
    SUPPORTED_CURRENCIES,
    DEFAULT_CURRENCY,
    normalizeCurrency,
    getActiveCurrency,
    setActiveCurrency,
    formatCurrency,
  };
})(window);
