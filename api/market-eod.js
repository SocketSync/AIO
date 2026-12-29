const {
  isPlainObject,
  enforceMethod
} = require('./_validation');

const CACHE_TTL_MS = 6 * 60 * 60 * 1000; // 6 hours (End-of-Day refresh cadence)
const SYMBOL_REGEX = /^[A-Z0-9.\-^=]{1,16}$/;
const MAX_SYMBOLS = 25;
const DEFAULT_USD_MYR = 4.45;

const quoteCache = new Map();

function round4(value) {
  return Math.round(Number(value) * 10000) / 10000;
}

function getCached(symbol) {
  const entry = quoteCache.get(symbol);
  if (!entry) return null;
  if (Date.now() - entry.ts > CACHE_TTL_MS) {
    quoteCache.delete(symbol);
    return null;
  }
  return entry.data;
}

function setCached(symbol, data) {
  if (quoteCache.size >= 200) {
    const oldest = quoteCache.keys().next().value;
    if (oldest !== undefined) quoteCache.delete(oldest);
  }
  quoteCache.set(symbol, { data, ts: Date.now() });
}

function normalizeSymbols(rawInput) {
  let rawList = [];
  if (Array.isArray(rawInput)) {
    rawList = rawInput;
  } else if (typeof rawInput === 'string') {
    rawList = rawInput.split(',');
  }
  const unique = [];
  const seen = new Set();
  for (const item of rawList) {
    const sym = String(item || '').trim().toUpperCase();
    if (!sym || !SYMBOL_REGEX.test(sym) || seen.has(sym)) continue;
    seen.add(sym);
    unique.push(sym);
    if (unique.length >= MAX_SYMBOLS) break;
  }
  return unique;
}

async function fetchYahooEodQuote(symbol, { force = false } = {}) {
  if (!force) {
    const cached = getCached(symbol);
    if (cached) {
      return { ...cached, cached: true };
    }
  }

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 7000);
  try {
    const url = `https://query1.finance.yahoo.com/v8/finance/chart/${encodeURIComponent(symbol)}?range=5d&interval=1d`;
    const response = await fetch(url, {
      method: 'GET',
      headers: {
        'User-Agent': 'Mozilla/5.0 (compatible; FinWiseEOD/1.0)',
        Accept: 'application/json'
      },
      signal: controller.signal
    });

    if (!response.ok) {
      return {
        symbol,
        ok: false,
        error: `Market source returned HTTP ${response.status}`
      };
    }

    const payload = await response.json();
    const result = payload?.chart?.result?.[0];
    if (!result || !result.meta) {
      return {
        symbol,
        ok: false,
        error: 'Symbol not found or no market data available.'
      };
    }

    const meta = result.meta;
    const rawCloses = Array.isArray(result.indicators?.quote?.[0]?.close)
      ? result.indicators.quote[0].close.filter(v => typeof v === 'number' && Number.isFinite(v))
      : [];

    const lastCloseRaw =
      typeof meta.regularMarketPrice === 'number' && Number.isFinite(meta.regularMarketPrice)
        ? meta.regularMarketPrice
        : rawCloses.length > 0
          ? rawCloses[rawCloses.length - 1]
          : null;

    if (lastCloseRaw === null) {
      return {
        symbol,
        ok: false,
        error: 'No valid closing price returned.'
      };
    }

    const prevCloseRaw =
      rawCloses.length >= 2
        ? rawCloses[rawCloses.length - 2]
        : typeof meta.chartPreviousClose === 'number' && Number.isFinite(meta.chartPreviousClose)
          ? meta.chartPreviousClose
          : lastCloseRaw;

    const closePrice = round4(lastCloseRaw);
    const previousClose = round4(prevCloseRaw);
    const change = round4(closePrice - previousClose);
    const changePercent = previousClose > 0
      ? Math.round(((closePrice - previousClose) / previousClose) * 10000) / 100
      : 0;

    const quote = {
      symbol,
      ok: true,
      name: String(meta.shortName || meta.longName || symbol).slice(0, 80),
      currency: String(meta.currency || (symbol.endsWith('.KL') ? 'MYR' : 'USD')).toUpperCase(),
      closePrice,
      previousClose,
      change,
      changePercent,
      marketState: String(meta.marketState || 'CLOSED'),
      marketTime: meta.regularMarketTime
        ? new Date(meta.regularMarketTime * 1000).toISOString()
        : new Date().toISOString(),
      cached: false
    };
    setCached(symbol, quote);
    return quote;
  } catch (err) {
    return {
      symbol,
      ok: false,
      error: err && err.name === 'AbortError'
        ? 'Market lookup timed out.'
        : (err?.message || 'Market lookup failed.')
    };
  } finally {
    clearTimeout(timer);
  }
}

const handler = async (req, res) => {
  if (!enforceMethod(req, res, ['GET', 'POST'])) return;

  try {
    let rawSymbols = null;
    let force = false;

    if (req.method === 'POST') {
      if (req.body !== undefined && req.body !== null && !isPlainObject(req.body)) {
        return res.status(400).json({
          success: false,
          code: 'INVALID_BODY',
          message: 'Request body must be a JSON object.'
        });
      }
      rawSymbols = req.body?.symbols;
      force = Boolean(req.body?.force);
    } else {
      rawSymbols = req.query?.symbols;
      force = String(req.query?.force || '').toLowerCase() === 'true';
    }

    const symbols = normalizeSymbols(rawSymbols);
    if (symbols.length === 0) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_SYMBOLS',
        message: 'Provide at least one valid ticker symbol (e.g., AAPL, NVDA, VOO, 1155.KL).'
      });
    }

    const [quotes, fxQuote] = await Promise.all([
      Promise.all(symbols.map(sym => fetchYahooEodQuote(sym, { force }))),
      fetchYahooEodQuote('MYR=X', { force })
    ]);

    const usdMyrRate = fxQuote && fxQuote.ok && fxQuote.closePrice > 0
      ? fxQuote.closePrice
      : DEFAULT_USD_MYR;

    const cachedCount = quotes.filter(q => q.cached).length;

    return res.status(200).json({
      success: true,
      mode: 'end-of-day',
      fetchedAt: new Date().toISOString(),
      cachedCount,
      fxRates: {
        USD_MYR: usdMyrRate
      },
      quotes
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      code: 'SERVER_ERROR',
      message: error.message || 'Failed to fetch end-of-day market prices.'
    });
  }
};

handler._clearCache = () => quoteCache.clear();
handler.normalizeSymbols = normalizeSymbols;

module.exports = handler;
