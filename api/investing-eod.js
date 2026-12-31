const {
  enforceMethod,
  enforceBodySize,
  enforceVerifiedRateLimit,
  constantTimeEquals
} = require('./_validation');
const { createSlidingWindowLimiter } = require('./lib/abuse-guard');

const investingAuthLimiter = createSlidingWindowLimiter({ maxRequests: 30, windowMs: 60 * 1000 });
const investingAnonLimiter = createSlidingWindowLimiter({ maxRequests: 15, windowMs: 60 * 1000 });

const MYT_OFFSET_MS = 8 * 60 * 60 * 1000;
const SYMBOL_REGEX = /^[A-Z0-9.\-^=]{1,20}$/;
const MAX_SYMBOLS = 30;
const DEFAULT_USD_MYR = 4.45;
const CRON_BENCHMARK_SYMBOLS = ['1155.KL', '1295.KL', '1023.KL', '5347.KL', 'AAPL', 'NVDA', 'VOO'];

const slotQuoteCache = new Map();
let cachedFxRate = null;

function round4(value) {
  const num = Number(value);
  if (!Number.isFinite(num)) return 0;
  return Math.round(num * 10000) / 10000;
}

function pad2(n) {
  return String(n).padStart(2, '0');
}

function toMytDate(dateInput) {
  const ms = dateInput instanceof Date ? dateInput.getTime() : Number(dateInput || Date.now());
  return new Date(ms + MYT_OFFSET_MS);
}

function formatYmd(d) {
  return `${d.getUTCFullYear()}-${pad2(d.getUTCMonth() + 1)}-${pad2(d.getUTCDate())}`;
}

/**
 * Daily 7:00 PM MYT (19:00 UTC+8) sync slot helpers.
 * Example: 2026-12-30 14:15 MYT -> latestSlot = "2026-12-29 19:00 MYT", nextSlot = "2026-12-30 19:00 MYT"
 * Example: 2026-12-30 19:05 MYT -> latestSlot = "2026-12-30 19:00 MYT", nextSlot = "2026-12-31 19:00 MYT"
 */
function getLatestMyt7pmSlot(now = new Date()) {
  const myt = toMytDate(now);
  const hour = myt.getUTCHours();
  const slotDate = new Date(myt.getTime());
  if (hour < 19) {
    slotDate.setUTCDate(slotDate.getUTCDate() - 1);
  }
  return `${formatYmd(slotDate)} 19:00 MYT`;
}

function getNextMyt7pmSlot(now = new Date()) {
  const myt = toMytDate(now);
  const hour = myt.getUTCHours();
  const slotDate = new Date(myt.getTime());
  if (hour >= 19) {
    slotDate.setUTCDate(slotDate.getUTCDate() + 1);
  }
  const isoUtcMs = Date.UTC(
    slotDate.getUTCFullYear(),
    slotDate.getUTCMonth(),
    slotDate.getUTCDate(),
    11, 0, 0, 0
  );
  return {
    slot: `${formatYmd(slotDate)} 19:00 MYT`,
    iso: new Date(isoUtcMs).toISOString(),
    msUntil: Math.max(0, isoUtcMs - (now instanceof Date ? now.getTime() : Number(now)))
  };
}

function normalizeSymbol(rawSymbol, market = '') {
  let sym = String(rawSymbol || '').trim().toUpperCase().replace(/\s+/g, '');
  if (!sym) return '';
  if (/^\d{4}$/.test(sym) && (!market || String(market).toUpperCase() === 'MY')) {
    sym = `${sym}.KL`;
  }
  if (/^\d{4}\.KLSE$/.test(sym)) {
    sym = sym.replace(/\.KLSE$/, '.KL');
  }
  if (!SYMBOL_REGEX.test(sym)) return '';
  return sym;
}

function normalizeSymbols(rawInput, defaultMarket = '') {
  let list = [];
  if (Array.isArray(rawInput)) list = rawInput;
  else if (typeof rawInput === 'string') list = rawInput.split(',');
  const out = [];
  const seen = new Set();
  for (const item of list) {
    const sym = normalizeSymbol(item, defaultMarket);
    if (!sym || seen.has(sym)) continue;
    seen.add(sym);
    out.push(sym);
    if (out.length >= MAX_SYMBOLS) break;
  }
  return out;
}

function toTwelveDataSymbol(symbol) {
  const sym = normalizeSymbol(symbol);
  if (sym.endsWith('.KL')) {
    return `${sym.slice(0, -3)}:KLSE`;
  }
  return sym;
}

function toEodhdSymbol(symbol) {
  const sym = normalizeSymbol(symbol);
  if (sym.endsWith('.KL')) {
    return `${sym.slice(0, -3)}.KLSE`;
  }
  if (!sym.includes('.')) {
    return `${sym}.US`;
  }
  return sym;
}

function getConfiguredProvider() {
  const genericKey = (process.env.MARKET_API_KEY || '').trim();
  const genericProvider = (process.env.MARKET_API_PROVIDER || 'twelvedata').trim().toLowerCase();

  if ((process.env.TWELVEDATA_API_KEY || '').trim()) {
    return { name: 'twelvedata', apiKey: process.env.TWELVEDATA_API_KEY.trim() };
  }
  if ((process.env.EODHD_API_KEY || '').trim()) {
    return { name: 'eodhd', apiKey: process.env.EODHD_API_KEY.trim() };
  }
  if ((process.env.ALPHA_VANTAGE_API_KEY || '').trim()) {
    return { name: 'alphavantage', apiKey: process.env.ALPHA_VANTAGE_API_KEY.trim() };
  }
  if (genericKey) {
    const normalized = ['twelvedata', 'eodhd', 'alphavantage'].includes(genericProvider)
      ? genericProvider
      : 'twelvedata';
    return { name: normalized, apiKey: genericKey };
  }
  return { name: 'yahoo', apiKey: '' };
}

function _clearCache() {
  slotQuoteCache.clear();
  cachedFxRate = null;
  investingAuthLimiter.reset();
  investingAnonLimiter.reset();
}

function getCachedQuote(symbol, slot) {
  const key = `${symbol}::${slot}`;
  return slotQuoteCache.get(key) || null;
}

function setCachedQuote(symbol, slot, quote) {
  if (slotQuoteCache.size >= 300) {
    const oldest = slotQuoteCache.keys().next().value;
    if (oldest !== undefined) slotQuoteCache.delete(oldest);
  }
  slotQuoteCache.set(`${symbol}::${slot}`, quote);
}

async function fetchJsonWithTimeout(url, options = {}, timeoutMs = 8000) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const res = await fetch(url, { ...options, signal: controller.signal });
    if (!res.ok) {
      throw new Error(`HTTP ${res.status}`);
    }
    return await res.json();
  } finally {
    clearTimeout(timer);
  }
}

async function fetchTwelveDataQuote(symbol, apiKey) {
  const mapped = toTwelveDataSymbol(symbol);
  const url = `https://api.twelvedata.com/quote?symbol=${encodeURIComponent(mapped)}&apikey=${encodeURIComponent(apiKey)}`;
  const data = await fetchJsonWithTimeout(url);
  if (!data || data.status === 'error' || !data.close) {
    throw new Error((data && data.message) || 'Twelve Data quote unavailable');
  }
  const price = round4(data.close);
  if (price <= 0) throw new Error('Invalid price from Twelve Data');
  const prevClose = round4(data.previous_close || price);
  const change = round4(data.change != null ? data.change : price - prevClose);
  const changePercent = round4(data.percent_change != null ? data.percent_change : (prevClose > 0 ? ((price - prevClose) / prevClose) * 100 : 0));
  return {
    symbol,
    name: String(data.name || symbol).slice(0, 100),
    price,
    previousClose: prevClose,
    change,
    changePercent,
    currency: String(data.currency || (symbol.endsWith('.KL') ? 'MYR' : 'USD')).toUpperCase(),
    exchange: String(data.exchange || (symbol.endsWith('.KL') ? 'KLSE' : 'US')),
    marketDate: String(data.datetime || '').slice(0, 10),
    source: 'twelvedata'
  };
}

async function fetchEodhdQuote(symbol, apiKey) {
  const mapped = toEodhdSymbol(symbol);
  const url = `https://eodhd.com/api/eod/${encodeURIComponent(mapped)}?api_token=${encodeURIComponent(apiKey)}&fmt=json&order=d&limit=2`;
  const data = await fetchJsonWithTimeout(url);
  if (!Array.isArray(data) || data.length === 0 || !data[0].close) {
    throw new Error('EODHD quote unavailable');
  }
  const latest = data[0];
  const prev = data[1] || latest;
  const price = round4(latest.close);
  const prevClose = round4(prev.close || price);
  return {
    symbol,
    name: symbol,
    price,
    previousClose: prevClose,
    change: round4(price - prevClose),
    changePercent: prevClose > 0 ? round4(((price - prevClose) / prevClose) * 100) : 0,
    currency: symbol.endsWith('.KL') ? 'MYR' : 'USD',
    exchange: symbol.endsWith('.KL') ? 'KLSE' : 'US',
    marketDate: String(latest.date || '').slice(0, 10),
    source: 'eodhd'
  };
}

async function fetchAlphaVantageQuote(symbol, apiKey) {
  const avSymbol = symbol.endsWith('.KL') ? symbol : symbol;
  const url = `https://www.alphavantage.co/query?function=GLOBAL_QUOTE&symbol=${encodeURIComponent(avSymbol)}&apikey=${encodeURIComponent(apiKey)}`;
  const data = await fetchJsonWithTimeout(url);
  const q = data && data['Global Quote'];
  if (!q || !q['05. price']) {
    throw new Error('Alpha Vantage quote unavailable');
  }
  const price = round4(q['05. price']);
  const prevClose = round4(q['08. previous close'] || price);
  const pctStr = String(q['10. change percent'] || '0').replace('%', '');
  return {
    symbol,
    name: symbol,
    price,
    previousClose: prevClose,
    change: round4(q['09. change'] || price - prevClose),
    changePercent: round4(pctStr),
    currency: symbol.endsWith('.KL') ? 'MYR' : 'USD',
    exchange: symbol.endsWith('.KL') ? 'KLSE' : 'US',
    marketDate: String(q['07. latest trading day'] || '').slice(0, 10),
    source: 'alphavantage'
  };
}

async function fetchYahooEodQuote(symbol) {
  const url = `https://query1.finance.yahoo.com/v8/finance/chart/${encodeURIComponent(symbol)}?interval=1d&range=5d`;
  const data = await fetchJsonWithTimeout(url, {
    headers: { 'User-Agent': 'Mozilla/5.0 (compatible; FinWise/1.0)' }
  });
  const result = data && data.chart && Array.isArray(data.chart.result) ? data.chart.result[0] : null;
  if (!result || !result.meta) {
    throw new Error(`No Yahoo chart data for ${symbol}`);
  }
  const meta = result.meta;
  const closes = (result.indicators && result.indicators.quote && result.indicators.quote[0] && Array.isArray(result.indicators.quote[0].close))
    ? result.indicators.quote[0].close.filter((v) => Number.isFinite(Number(v)) && Number(v) > 0)
    : [];
  const price = round4(meta.regularMarketPrice || (closes.length ? closes[closes.length - 1] : 0));
  if (price <= 0) {
    throw new Error(`Invalid price for ${symbol}`);
  }
  const prevClose = round4(
    meta.chartPreviousClose || meta.previousClose || (closes.length >= 2 ? closes[closes.length - 2] : price)
  );
  const change = round4(price - prevClose);
  const changePercent = prevClose > 0 ? round4((change / prevClose) * 100) : 0;
  const marketTimeSec = Number(meta.regularMarketTime || 0);
  const marketDate = marketTimeSec > 0 ? new Date(marketTimeSec * 1000).toISOString().slice(0, 10) : '';
  return {
    symbol,
    name: String(meta.longName || meta.shortName || symbol).slice(0, 100),
    price,
    previousClose: prevClose,
    change,
    changePercent,
    currency: String(meta.currency || (symbol.endsWith('.KL') ? 'MYR' : 'USD')).toUpperCase(),
    exchange: String(meta.exchangeName || (symbol.endsWith('.KL') ? 'KLS' : 'US')),
    marketDate,
    source: 'yahoo_eod'
  };
}

async function fetchQuoteForSymbol(symbol, { slot, force = false } = {}) {
  if (!force) {
    const cached = getCachedQuote(symbol, slot);
    if (cached) return { ...cached, cached: true };
  }

  const provider = getConfiguredProvider();
  let quote = null;
  let providerError = null;

  if (provider.apiKey) {
    try {
      if (provider.name === 'twelvedata') {
        quote = await fetchTwelveDataQuote(symbol, provider.apiKey);
      } else if (provider.name === 'eodhd') {
        quote = await fetchEodhdQuote(symbol, provider.apiKey);
      } else if (provider.name === 'alphavantage') {
        quote = await fetchAlphaVantageQuote(symbol, provider.apiKey);
      }
    } catch (err) {
      providerError = err.message || 'Provider error';
    }
  }

  if (!quote) {
    try {
      quote = await fetchYahooEodQuote(symbol);
      if (providerError) {
        quote.fallbackReason = `${provider.name}: ${providerError}`;
      }
    } catch (err) {
      return {
        symbol,
        error: err.message || providerError || 'Failed to fetch quote',
        source: provider.name
      };
    }
  }

  setCachedQuote(symbol, slot, quote);
  return { ...quote, cached: false };
}

async function fetchUsdMyrRate(slot, force = false) {
  if (!force && cachedFxRate && cachedFxRate.slot === slot && cachedFxRate.rate > 0) {
    return cachedFxRate.rate;
  }
  const provider = getConfiguredProvider();
  if (provider.apiKey && provider.name === 'twelvedata') {
    try {
      const url = `https://api.twelvedata.com/exchange_rate?symbol=USD/MYR&apikey=${encodeURIComponent(provider.apiKey)}`;
      const data = await fetchJsonWithTimeout(url);
      const rate = round4(data && data.rate);
      if (rate > 1 && rate < 15) {
        cachedFxRate = { slot, rate };
        return rate;
      }
    } catch (_) { }
  }
  try {
    const fxQuote = await fetchYahooEodQuote('MYR=X');
    if (fxQuote && fxQuote.price > 1 && fxQuote.price < 15) {
      cachedFxRate = { slot, rate: fxQuote.price };
      return fxQuote.price;
    }
  } catch (_) { }
  return DEFAULT_USD_MYR;
}

async function runSupabaseCronSync(quotesMap, slot) {
  const supabaseUrl = (process.env.SUPABASE_URL || '').trim().replace(/\/+$/, '');
  const serviceKey = (process.env.SUPABASE_SERVICE_ROLE_KEY || '').trim();
  if (!supabaseUrl || !serviceKey) {
    return { updated: 0, skipped: 'SUPABASE_SERVICE_ROLE_KEY not configured' };
  }
  const headers = {
    apikey: serviceKey,
    Authorization: `Bearer ${serviceKey}`,
    'Content-Type': 'application/json',
    Prefer: 'return=minimal'
  };
  let updated = 0;
  const nowIso = new Date().toISOString();
  for (const [symbol, quote] of Object.entries(quotesMap)) {
    if (!quote || quote.error || !(quote.price > 0)) continue;
    try {
      const url = `${supabaseUrl}/rest/v1/investment_holdings?symbol=eq.${encodeURIComponent(symbol)}`;
      const res = await fetch(url, {
        method: 'PATCH',
        headers,
        body: JSON.stringify({
          last_close_price: quote.price,
          previous_close: quote.previousClose,
          last_synced_slot: slot,
          last_synced_at: nowIso
        })
      });
      if (res.ok) updated += 1;
    } catch (_) { }
  }
  return { updated, slot };
}

async function fetchHeldSymbolsFromSupabase() {
  const supabaseUrl = (process.env.SUPABASE_URL || '').trim().replace(/\/+$/, '');
  const serviceKey = (process.env.SUPABASE_SERVICE_ROLE_KEY || '').trim();
  if (!supabaseUrl || !serviceKey) return [];
  try {
    const res = await fetch(`${supabaseUrl}/rest/v1/investment_holdings?select=symbol`, {
      headers: {
        apikey: serviceKey,
        Authorization: `Bearer ${serviceKey}`
      }
    });
    if (!res.ok) return [];
    const rows = await res.json();
    if (!Array.isArray(rows)) return [];
    return normalizeSymbols(rows.map((r) => r && r.symbol));
  } catch (_) {
    return [];
  }
}

async function handler(req, res) {
  if (!enforceMethod(req, res, ['GET', 'POST'])) return;

  if (req.method === 'POST' && req.body !== undefined) {
    const sizeCheck = enforceBodySize(req.body, 16 * 1024);
    if (!sizeCheck.ok) {
      res.status(sizeCheck.status).json({
        success: false,
        code: sizeCheck.code,
        error: sizeCheck.message
      });
      return;
    }
  }

  const isCron = String((req.query && req.query.cron) || '') === '1';
  if (isCron) {
    const cronSecret = (process.env.CRON_SECRET || '').trim();
    if (!cronSecret) {
      res.status(503).json({
        success: false,
        code: 'CRON_SECRET_MISSING',
        error: 'CRON_SECRET is not configured on the server.'
      });
      return;
    }
    const authHeader = String((req.headers && req.headers.authorization) || '').trim();
    if (!constantTimeEquals(authHeader, `Bearer ${cronSecret}`)) {
      res.status(401).json({
        success: false,
        code: 'UNAUTHORIZED_CRON',
        error: 'Unauthorized cron invocation.'
      });
      return;
    }
  } else {
    if (!(await enforceVerifiedRateLimit(req, res, {
      authLimiter: investingAuthLimiter,
      anonLimiter: investingAnonLimiter,
      endpointName: 'investing-eod',
    }))) return;
  }
  const force = isCron || String((req.query && req.query.force) || (req.body && req.body.force) || '') === '1';
  const rawSymbols = req.method === 'POST'
    ? (req.body && (req.body.symbols || req.body.symbol))
    : (req.query && (req.query.symbols || req.query.symbol));

  let symbols = normalizeSymbols(rawSymbols);
  if (isCron && symbols.length === 0) {
    const held = await fetchHeldSymbolsFromSupabase();
    symbols = normalizeSymbols([...held, ...CRON_BENCHMARK_SYMBOLS]);
  }
  if (symbols.length === 0) {
    res.status(400).json({
      success: false,
      error: 'Please provide at least one stock symbol (e.g. 1155.KL, AAPL, NVDA).'
    });
    return;
  }

  const now = new Date();
  const slot = getLatestMyt7pmSlot(now);
  const nextSync = getNextMyt7pmSlot(now);
  const provider = getConfiguredProvider();

  const [usdMyr, results] = await Promise.all([
    fetchUsdMyrRate(slot, force),
    Promise.all(symbols.map((sym) => fetchQuoteForSymbol(sym, { slot, force })))
  ]);

  const quotes = {};
  const errors = [];
  for (const r of results) {
    if (r.error) {
      errors.push({ symbol: r.symbol, error: r.error });
    } else {
      quotes[r.symbol] = r;
    }
  }

  let cronResult = null;
  if (isCron) {
    cronResult = await runSupabaseCronSync(quotes, slot);
  }

  res.status(200).json({
    success: Object.keys(quotes).length > 0 || errors.length === 0,
    provider: provider.name,
    apiKeyConfigured: Boolean(provider.apiKey),
    syncSchedule: 'Daily 7:00 PM MYT (19:00 UTC+8)',
    slot,
    nextSyncSlot: nextSync.slot,
    nextSyncIso: nextSync.iso,
    msUntilNextSync: nextSync.msUntil,
    usdMyr,
    fetchedAt: now.toISOString(),
    quotes,
    errors,
    ...(cronResult ? { cronResult } : {})
  });
}

handler.normalizeSymbol = normalizeSymbol;
handler.normalizeSymbols = normalizeSymbols;
handler.toTwelveDataSymbol = toTwelveDataSymbol;
handler.toEodhdSymbol = toEodhdSymbol;
handler.getLatestMyt7pmSlot = getLatestMyt7pmSlot;
handler.getNextMyt7pmSlot = getNextMyt7pmSlot;
handler.getConfiguredProvider = getConfiguredProvider;
handler._clearCache = _clearCache;

module.exports = handler;
