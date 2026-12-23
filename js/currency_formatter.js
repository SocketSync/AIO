const CURRENCY_META = {
  MYR: { symbol: 'RM', decimals: 2 },
  USD: { symbol: '$', decimals: 2 },
  SGD: { symbol: 'S$', decimals: 2 },
  EUR: { symbol: '\u20AC', decimals: 2 },
  GBP: { symbol: '\u00A3', decimals: 2 },
  JPY: { symbol: '\u00A5', decimals: 0 },
};

function formatCurrency(amount, currency) {
  const code = (currency == null ? 'MYR' : String(currency).trim().toUpperCase());
  const meta = CURRENCY_META[code] || CURRENCY_META.MYR;
  const { symbol, decimals } = meta;

  let value = 0;
  if (typeof amount === 'number') {
    value = amount;
  } else if (typeof amount === 'string') {
    const parsed = Number(amount.trim());
    value = isNaN(parsed) ? 0 : parsed;
  }
  if (!isFinite(value)) value = 0;
  if (Object.is(value, -0)) value = 0;

  const factor = Math.pow(10, decimals);
  const rounded = Math.round(value * factor) / factor;
  const normalized = rounded === 0 ? 0 : rounded;
  const sign = normalized < 0 ? '-' : '';
  const absVal = Math.abs(normalized);

  const fixed = absVal.toFixed(decimals);
  const parts = fixed.split('.');
  parts[0] = parts[0].replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  const formatted = decimals > 0 ? parts.join('.') : parts[0];
  return `${sign}${symbol} ${formatted}`;
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports = { formatCurrency };
}
if (typeof window !== 'undefined') {
  window.CurrencyFormatter = { formatCurrency };
}
