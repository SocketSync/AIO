/**
 * AIO-185: Centralized Currency Formatting Utility for FinWise Web Portal
 * Supports MYR/RM, USD, SGD, EUR, GBP, JPY, AUD, signed formatting, compact notation, and safe NaN/null handling.
 */
(function (global) {
  const SYMBOL_MAP = {
    MYR: 'RM',
    RM: 'RM',
    USD: '$',
    SGD: 'S$',
    EUR: '€',
    GBP: '£',
    JPY: '¥',
    AUD: 'A$'
  };

  function resolveSymbol(currency) {
    const key = String(currency || 'MYR').trim().toUpperCase();
    return SYMBOL_MAP[key] || key || 'RM';
  }

  /**
   * Formats a numeric amount safely with currency symbol, grouping, optional sign, and optional compact notation.
   * @param {number|string|null|undefined} amount
   * @param {string} [currency='MYR']
   * @param {{ signed?: boolean, compact?: boolean, decimals?: number, showSymbol?: boolean }} [options]
   * @returns {string}
   */
  function formatCurrency(amount, currency = 'MYR', options = {}) {
    const numeric = typeof amount === 'number' ? amount : Number(amount);
    const safeVal = Number.isFinite(numeric) ? numeric : 0;
    const {
      signed = false,
      compact = false,
      decimals = 2,
      showSymbol = true
    } = options || {};

    const symbol = resolveSymbol(currency);
    const isNeg = safeVal < 0;
    const absVal = Math.abs(safeVal);
    const signPrefix = isNeg ? '-' : (signed && absVal > 0 ? '+' : '');

    let formattedNum;
    if (compact && absVal >= 1000) {
      if (absVal >= 1000000) {
        formattedNum = (absVal / 1000000).toFixed(1).replace(/\.0$/, '') + 'M';
      } else {
        formattedNum = (absVal / 1000).toFixed(1).replace(/\.0$/, '') + 'K';
      }
    } else {
      formattedNum = absVal.toLocaleString('en-MY', {
        minimumFractionDigits: decimals,
        maximumFractionDigits: decimals
      });
    }

    return showSymbol ? `${signPrefix}${symbol} ${formattedNum}` : `${signPrefix}${formattedNum}`;
  }

  function formatNumber(amount, decimals = 2) {
    return formatCurrency(amount, 'MYR', { decimals, showSymbol: false });
  }

  global.FinWiseCurrency = {
    resolveSymbol,
    formatCurrency,
    formatNumber
  };
})(window);
