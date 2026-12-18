'use strict';

const DEFAULT_WINDOW_DAYS = 14;
const MS_PER_DAY = 24 * 60 * 60 * 1000;

function roundCurrency(value) {
  const num = Number(value);
  if (!Number.isFinite(num)) return 0;
  return Math.round(num * 100) / 100;
}

function sanitizeLabel(raw, fallback, maxLen = 60) {
  const cleaned = String(raw == null ? '' : raw)
    .replace(/[\r\n\t<>]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  if (!cleaned) return fallback;
  return cleaned.slice(0, maxLen);
}

/**
 * Aggregates expense transactions within the trailing 14-day window (inclusive)
 * for backend AI purchase-insight generation (AIO-50).
 *
 * @param {Array<Object>} transactions Raw transaction records
 * @param {Object} [options] Optional overrides `{ now, windowDays }`
 * @returns {Object} Structured 14-day spending summary
 */
function aggregate14DayPurchases(transactions = [], options = {}) {
  const windowDays =
    Number.isInteger(options.windowDays) && options.windowDays > 0
      ? options.windowDays
      : DEFAULT_WINDOW_DAYS;
  const nowDate = options.now instanceof Date ? options.now : new Date(options.now || Date.now());
  const cutoffMs = nowDate.getTime() - windowDays * MS_PER_DAY;
  const nowMs = nowDate.getTime();

  const categoryMap = new Map();
  const merchantMap = new Map();
  let totalSpent = 0;
  let transactionCount = 0;

  if (Array.isArray(transactions)) {
    for (const tx of transactions) {
      if (!tx || typeof tx !== 'object') continue;
      if (tx.type && String(tx.type).toLowerCase() !== 'expense') continue;

      const amount = Number(tx.amount);
      if (!Number.isFinite(amount) || amount <= 0) continue;

      const txDate = new Date(tx.date || tx.transaction_date || nowMs);
      const txMs = txDate.getTime();
      if (!Number.isFinite(txMs) || txMs < cutoffMs || txMs > nowMs) continue;

      transactionCount += 1;
      totalSpent = roundCurrency(totalSpent + amount);

      const category = sanitizeLabel(tx.category || tx.categoryId, 'Other Expenses', 36);
      const catEntry = categoryMap.get(category) || { category, total: 0, count: 0 };
      catEntry.total = roundCurrency(catEntry.total + amount);
      catEntry.count += 1;
      categoryMap.set(category, catEntry);

      const merchant = sanitizeLabel(tx.merchant || tx.title, category, 60);
      const merchKey = merchant.toLowerCase();
      const merchEntry = merchantMap.get(merchKey) || { merchant, total: 0, count: 0 };
      merchEntry.total = roundCurrency(merchEntry.total + amount);
      merchEntry.count += 1;
      merchantMap.set(merchKey, merchEntry);
    }
  }

  const categoryTrends = Array.from(categoryMap.values())
    .sort((a, b) => b.total - a.total)
    .map((entry) => ({
      category: entry.category,
      total: entry.total,
      count: entry.count,
      sharePercent: totalSpent > 0 ? Math.round((entry.total / totalSpent) * 1000) / 10 : 0,
    }));

  const topMerchants = Array.from(merchantMap.values())
    .sort((a, b) => b.count - a.count || b.total - a.total)
    .slice(0, 5);

  const repeatMerchants = topMerchants.filter((entry) => entry.count >= 2);

  return {
    windowDays,
    asOf: nowDate.toISOString(),
    transactionCount,
    totalSpent,
    dailyAverage: roundCurrency(totalSpent / windowDays),
    categoryTrends,
    topMerchants,
    repeatMerchants,
  };
}

/**
 * Builds a concise structured prompt for Gemini AI purchase insights based on
 * a pre-aggregated 14-day summary (avoids leaking raw internal IDs).
 *
 * @param {Object} summary Output from `aggregate14DayPurchases`
 * @param {string} [currency='RM'] Display currency prefix
 * @returns {string} Structured AI prompt
 */
function build14DayInsightPrompt(summary, currency = 'RM') {
  const safeCurrency = sanitizeLabel(currency, 'RM', 8);
  const categories = Array.isArray(summary?.categoryTrends) ? summary.categoryTrends : [];
  const repeats = Array.isArray(summary?.repeatMerchants) ? summary.repeatMerchants : [];

  const categoryLines = categories.length
    ? categories
        .slice(0, 5)
        .map((c) => `- ${c.category}: ${safeCurrency} ${c.total.toFixed(2)} (${c.sharePercent}%, ${c.count} tx)`)
        .join('\n')
    : '- No recent category spend recorded.';

  const repeatLines = repeats.length
    ? repeats
        .slice(0, 3)
        .map((m) => `- ${m.merchant}: ${m.count} visits (${safeCurrency} ${m.total.toFixed(2)})`)
        .join('\n')
    : '- No repeat merchant clusters detected.';

  return [
    `Analyze this user's trailing ${summary?.windowDays || DEFAULT_WINDOW_DAYS}-day spending summary in ${safeCurrency}:`,
    `Total Spent: ${safeCurrency} ${Number(summary?.totalSpent || 0).toFixed(2)} across ${summary?.transactionCount || 0} expenses`,
    `Daily Average: ${safeCurrency} ${Number(summary?.dailyAverage || 0).toFixed(2)}/day`,
    'Top Categories:',
    categoryLines,
    'Repeat Merchants:',
    repeatLines,
    'Respond with 1 concise, encouraging insight highlighting the largest trend and an actionable saving tip.',
  ].join('\n');
}

module.exports = {
  aggregate14DayPurchases,
  build14DayInsightPrompt,
};
