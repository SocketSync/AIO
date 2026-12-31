const crypto = require('crypto');
const {
  isPlainObject,
  enforceBodySize,
  enforceMethod,
  enforceVerifiedRateLimit,
  validateArrayField
} = require('./_validation');
const { createSlidingWindowLimiter } = require('./lib/abuse-guard');

const summaryAuthLimiter = createSlidingWindowLimiter({ maxRequests: 15, windowMs: 60 * 1000 });
const summaryAnonLimiter = createSlidingWindowLimiter({ maxRequests: 8, windowMs: 60 * 1000 });

/**
 * AIO-230: AI Monthly Financial Summary Endpoint (`POST /api/ai-monthly-summary`)
 * Computes live monthly ledger totals (income, expenses, net savings, top category)
 * and generates a concise executive narrative via the FinWise Flash-Lite Gemini chain.
 * Cleanly handles empty months (zero API tokens spent) and upstream API errors.
 */

const summaryCache = new Map();
const CACHE_TTL_MS = 10 * 60 * 1000;
const CACHE_MAX = 120;

const GEMINI_FLASH_LITE_CHAIN = [
  'gemini-2.5-flash-lite',
  'gemini-flash-lite-latest',
  'gemini-3-flash-preview',
  'gemini-2.5-flash'
];

function stripAccountTag(text) {
  return String(text || '').replace(/\n?\[\[fw_acc:.*?\]\]/g, '').trim();
}

function round2(n) {
  const num = Number(n);
  return Number.isFinite(num) ? Math.round(num * 100) / 100 : 0;
}

function formatRM(value, currency = 'RM') {
  const abs = Math.abs(round2(value));
  const sign = value < 0 ? '-' : '';
  return `${sign}${currency} ${abs.toLocaleString('en-MY', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  })}`;
}

function getCache(key) {
  const hit = summaryCache.get(key);
  if (!hit) return null;
  if (Date.now() - hit.ts > CACHE_TTL_MS) {
    summaryCache.delete(key);
    return null;
  }
  return hit.value;
}

function setCache(key, value) {
  if (summaryCache.size >= CACHE_MAX) {
    const oldest = summaryCache.keys().next().value;
    if (oldest !== undefined) summaryCache.delete(oldest);
  }
  summaryCache.set(key, { value, ts: Date.now() });
}

function aggregateMonthlyMetrics({ month, transactions = [], totals = null, monthlyBudget = 2500, currency = 'RM' }) {
  const normalizedMonth = /^\d{4}-\d{2}$/.test(String(month || ''))
    ? String(month)
    : new Date().toISOString().slice(0, 7);

  let totalIncome = 0;
  let totalExpenses = 0;
  let transactionCount = 0;
  const categoryTotals = {};

  if (Array.isArray(transactions) && transactions.length > 0) {
    const monthRows = transactions.filter((t) => {
      if (!t || typeof t !== 'object') return false;
      const d = String(t.date || t.transaction_date || '').slice(0, 7);
      return !d || d === normalizedMonth;
    });

    for (const row of monthRows) {
      const amt = round2(row.effectiveAmount != null ? row.effectiveAmount : row.amount);
      if (amt <= 0) continue;
      transactionCount += 1;
      if (row.type === 'income') {
        totalIncome += amt;
      } else {
        totalExpenses += amt;
        const cat = String(row.category || 'Other Expenses').trim().slice(0, 48) || 'Other Expenses';
        categoryTotals[cat] = round2((categoryTotals[cat] || 0) + amt);
      }
    }
  } else if (isPlainObject(totals)) {
    totalIncome = round2(totals.totalIncome);
    totalExpenses = round2(totals.totalExpenses);
    transactionCount = Math.max(0, parseInt(totals.transactionCount, 10) || (totalIncome > 0 || totalExpenses > 0 ? 1 : 0));
    if (Array.isArray(totals.categoryBreakdown)) {
      for (const c of totals.categoryBreakdown.slice(0, 12)) {
        if (!c || !c.category) continue;
        const amt = round2(c.amount);
        if (amt > 0) categoryTotals[String(c.category).slice(0, 48)] = amt;
      }
    }
  }

  totalIncome = round2(totalIncome);
  totalExpenses = round2(totalExpenses);
  const netSavings = round2(totalIncome - totalExpenses);
  const savingsRate = totalIncome > 0 ? Math.max(-100, Math.min(100, Math.round((netSavings / totalIncome) * 100))) : 0;
  const budget = Math.max(0, round2(monthlyBudget));
  const budgetUtilizationPct = budget > 0 ? Math.round((totalExpenses / budget) * 100) : 0;

  const categoryBreakdown = Object.entries(categoryTotals)
    .sort((a, b) => b[1] - a[1])
    .map(([category, amount]) => ({
      category,
      amount: round2(amount),
      sharePct: totalExpenses > 0 ? Math.round((amount / totalExpenses) * 100) : 0
    }));

  const topCategory = categoryBreakdown.length > 0 ? categoryBreakdown[0].category : null;
  const topCategoryAmount = categoryBreakdown.length > 0 ? categoryBreakdown[0].amount : 0;

  return {
    month: normalizedMonth,
    currency: String(currency || 'RM').slice(0, 8),
    isEmpty: transactionCount === 0 && totalIncome === 0 && totalExpenses === 0,
    transactionCount,
    totalIncome,
    totalExpenses,
    netSavings,
    savingsRate,
    monthlyBudget: budget,
    budgetUtilizationPct,
    topCategory,
    topCategoryAmount,
    categoryBreakdown: categoryBreakdown.slice(0, 8)
  };
}

function buildDeterministicSummary(metrics) {
  const { currency, month, totalIncome, totalExpenses, netSavings, savingsRate, topCategory, topCategoryAmount, monthlyBudget, budgetUtilizationPct } = metrics;
  if (metrics.isEmpty) {
    return {
      headline: `No Activity Recorded for ${month}`,
      summary: `There are no income or expense transactions logged for ${month} yet. Add your first transaction or scan a receipt to generate your personalized AI monthly review.`,
      actionTip: 'Log your primary monthly income and daily expenses to unlock savings rate and category alerts.'
    };
  }

  const flowVerdict = netSavings >= 0
    ? `You achieved a positive net savings of ${formatRM(netSavings, currency)} (${savingsRate}% savings rate) from ${formatRM(totalIncome, currency)} income against ${formatRM(totalExpenses, currency)} expenses.`
    : `Your expenses (${formatRM(totalExpenses, currency)}) exceeded income (${formatRM(totalIncome, currency)}) by ${formatRM(Math.abs(netSavings), currency)} this month.`;

  const topCatSentence = topCategory
    ? ` ${topCategory} was your largest spending category at ${formatRM(topCategoryAmount, currency)}.`
    : '';

  const actionTip = budgetUtilizationPct > 100
    ? `You reached ${budgetUtilizationPct}% of your ${formatRM(monthlyBudget, currency)} monthly budget—consider trimming ${topCategory || 'discretionary'} spend next month.`
    : (netSavings > 0
      ? `Consider allocating ${formatRM(round2(netSavings * 0.25), currency)} of your surplus toward your highest-priority savings goal.`
      : `Review ${topCategory || 'top'} expenses and set a category cap to bring monthly cash flow back into surplus.`);

  return {
    headline: netSavings >= 0 ? 'Healthy Monthly Surplus' : 'Monthly Cash Flow Deficit',
    summary: `${flowVerdict}${topCatSentence}`,
    actionTip
  };
}

async function callGeminiSummary(metrics, geminiKey, timeoutMs) {
  const prompt = `You are FinWise AI. Produce a concise JSON monthly financial summary for the user's ledger snapshot below.
STRICT OUTPUT: Return ONLY raw JSON with keys "headline" (max 6 words), "summary" (2 concise sentences citing exact ${metrics.currency} X.XX numbers), and "actionTip" (1 practical sentence).
Do NOT invent numbers outside this snapshot:
${JSON.stringify({
  month: metrics.month,
  currency: metrics.currency,
  totalIncome: metrics.totalIncome,
  totalExpenses: metrics.totalExpenses,
  netSavings: metrics.netSavings,
  savingsRatePct: metrics.savingsRate,
  monthlyBudget: metrics.monthlyBudget,
  budgetUtilizationPct: metrics.budgetUtilizationPct,
  topCategory: metrics.topCategory,
  topCategoryAmount: metrics.topCategoryAmount,
  topCategories: metrics.categoryBreakdown.slice(0, 4)
})}`;

  const deadline = Date.now() + timeoutMs;
  const attempts = [];

  for (const modelName of GEMINI_FLASH_LITE_CHAIN) {
    const remaining = deadline - Date.now();
    if (remaining < 1500) break;

    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), Math.min(8000, remaining));
    const generationConfig = {
      temperature: 0.35,
      maxOutputTokens: 220,
      responseMimeType: 'application/json'
    };
    const lower = modelName.toLowerCase();
    if (lower.startsWith('gemini-3') || lower === 'gemini-flash-lite-latest') {
      generationConfig.thinkingConfig = { thinkingLevel: 'MINIMAL' };
    } else if (lower.startsWith('gemini-2.5')) {
      generationConfig.thinkingConfig = { thinkingBudget: 0 };
    }

    try {
      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${modelName}:generateContent`,
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': geminiKey
          },
          signal: controller.signal,
          body: JSON.stringify({
            contents: [{ role: 'user', parts: [{ text: prompt }] }],
            generationConfig
          })
        }
      );

      if (response.ok) {
        const data = await response.json();
        const rawText = (data?.candidates?.[0]?.content?.parts || [])
          .filter((p) => !p.thought && typeof p.text === 'string')
          .map((p) => p.text)
          .join('')
          .trim()
          .replace(/^```json\s*/i, '')
          .replace(/```$/i, '')
          .trim();

        if (rawText) {
          const parsed = JSON.parse(rawText);
          if (parsed && typeof parsed.summary === 'string' && parsed.summary.trim()) {
            return {
              ok: true,
              model: modelName,
              narrative: {
                headline: stripAccountTag(parsed.headline || 'Monthly Financial Summary').slice(0, 80),
                summary: stripAccountTag(parsed.summary).slice(0, 500),
                actionTip: stripAccountTag(parsed.actionTip || '').slice(0, 260)
              }
            };
          }
        }
        attempts.push({ model: modelName, status: 502, reason: 'Malformed JSON from model' });
      } else {
        attempts.push({ model: modelName, status: response.status, reason: response.statusText || `HTTP ${response.status}` });
        if (response.status === 401 || response.status === 403) break;
      }
    } catch (err) {
      attempts.push({
        model: modelName,
        status: err && err.name === 'AbortError' ? 504 : 502,
        reason: err && err.message ? err.message : 'Network error'
      });
    } finally {
      clearTimeout(timer);
    }
  }

  return { ok: false, attempts };
}

async function handler(req, res) {
  if (!enforceMethod(req, res, ['POST'])) return;

  try {
    if (!isPlainObject(req.body)) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_BODY',
        message: 'Request body must be a JSON object.'
      });
    }

    const sizeCheck = enforceBodySize(req.body, 128 * 1024);
    if (!sizeCheck.ok) {
      return res.status(sizeCheck.status).json({
        success: false,
        code: sizeCheck.code,
        message: sizeCheck.message
      });
    }

    const txCheck = validateArrayField(req.body.transactions, 'transactions', {
      maxItems: 500,
      required: false
    });
    if (!txCheck.ok) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_TRANSACTIONS',
        message: txCheck.message
      });
    }

    if (!(await enforceVerifiedRateLimit(req, res, {
      authLimiter: summaryAuthLimiter,
      anonLimiter: summaryAnonLimiter,
      endpointName: 'ai-monthly-summary',
    }))) return;

    const metrics = aggregateMonthlyMetrics({
      month: req.body.month,
      transactions: txCheck.value,
      totals: req.body.totals,
      monthlyBudget: req.body.monthlyBudget,
      currency: req.body.currency
    });

    // Empty-month fast path: return clean state without spending Gemini tokens
    if (metrics.isEmpty) {
      return res.status(200).json({
        success: true,
        source: 'empty-month',
        model: null,
        metrics,
        narrative: buildDeterministicSummary(metrics)
      });
    }

    const cacheKey = crypto
      .createHash('sha256')
      .update(JSON.stringify({
        m: metrics.month,
        i: metrics.totalIncome,
        e: metrics.totalExpenses,
        c: metrics.topCategory,
        b: metrics.monthlyBudget
      }))
      .digest('hex');

    if (!req.body.forceRefresh) {
      const cached = getCache(cacheKey);
      if (cached) {
        return res.status(200).json({ ...cached, cached: true });
      }
    }

    const geminiKey = (process.env.GEMINI_API_KEY || '').trim();
    const hasKey = geminiKey.length > 20 && !geminiKey.includes('your-gemini');

    if (!hasKey) {
      const fallbackPayload = {
        success: true,
        source: 'deterministic-fallback',
        degraded: true,
        errorReason: 'GEMINI_API_KEY is not configured on this server.',
        model: null,
        metrics,
        narrative: buildDeterministicSummary(metrics)
      };
      return res.status(200).json(fallbackPayload);
    }

    const aiResult = await callGeminiSummary(metrics, geminiKey, 18000);
    if (aiResult.ok) {
      const payload = {
        success: true,
        source: 'gemini',
        degraded: false,
        model: aiResult.model,
        engine: aiResult.model.includes('flash-lite') ? 'Gemini Flash-Lite' : 'Powered by Gemini',
        metrics,
        narrative: aiResult.narrative
      };
      setCache(cacheKey, payload);
      return res.status(200).json(payload);
    }

    const lastAttempt = (aiResult.attempts && aiResult.attempts[aiResult.attempts.length - 1]) || {
      status: 502,
      reason: 'AI service unavailable'
    };
    return res.status(200).json({
      success: true,
      source: 'deterministic-fallback',
      degraded: true,
      errorReason: `Gemini fallback (${lastAttempt.status}): ${lastAttempt.reason}`,
      model: null,
      metrics,
      narrative: buildDeterministicSummary(metrics)
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      code: 'SERVER_ERROR',
      message: error && error.message ? error.message : 'Failed to generate AI monthly summary.'
    });
  }
}

handler.aggregateMonthlyMetrics = aggregateMonthlyMetrics;
handler.buildDeterministicSummary = buildDeterministicSummary;
handler.GEMINI_FLASH_LITE_CHAIN = GEMINI_FLASH_LITE_CHAIN;

module.exports = handler;
