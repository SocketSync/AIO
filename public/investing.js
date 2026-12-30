/**
 * FinWise Investing (Moomoo Portfolio & Daily 7:00 PM MYT EOD Sync)
 * Pure client-side engine with localStorage persistence + optional Supabase sync
 * (gracefully falls back to localStorage when investment_holdings is not migrated yet).
 */
(function (root, factory) {
  const api = factory(root);
  if (typeof module !== 'undefined' && module.exports) {
    module.exports = api;
  }
  if (typeof root !== 'undefined') {
    root.FinWiseInvesting = api;
  }
})(typeof window !== 'undefined' ? window : globalThis, function (root) {
  'use strict';

  const STORAGE_PREFIX = 'finwise_investing_v1_';
  const MYT_OFFSET_MS = 8 * 60 * 60 * 1000;
  const DEFAULT_USD_MYR = 4.45;
  const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

  const POPULAR_STOCKS = [
    // Bursa Malaysia (MYR)
    { symbol: '1155.KL', code: '1155', name: 'Maybank', fullName: 'Malayan Banking Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '1295.KL', code: '1295', name: 'Public Bank', fullName: 'Public Bank Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '1023.KL', code: '1023', name: 'CIMB', fullName: 'CIMB Group Holdings', market: 'MY', currency: 'MYR' },
    { symbol: '5347.KL', code: '5347', name: 'Tenaga Nasional', fullName: 'Tenaga Nasional Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '5819.KL', code: '5819', name: 'Hong Leong Bank', fullName: 'Hong Leong Bank Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '1066.KL', code: '1066', name: 'RHB Bank', fullName: 'RHB Bank Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '6033.KL', code: '6033', name: 'Petronas Gas', fullName: 'PETRONAS Gas Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '8869.KL', code: '8869', name: 'Press Metal', fullName: 'Press Metal Aluminium', market: 'MY', currency: 'MYR' },
    { symbol: '5225.KL', code: '5225', name: 'IHH Healthcare', fullName: 'IHH Healthcare Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '5398.KL', code: '5398', name: 'Gamuda', fullName: 'Gamuda Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '5211.KL', code: '5211', name: 'Sunway', fullName: 'Sunway Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '6742.KL', code: '6742', name: 'YTL Power', fullName: 'YTL Power International', market: 'MY', currency: 'MYR' },
    { symbol: '6012.KL', code: '6012', name: 'Maxis', fullName: 'Maxis Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '6947.KL', code: '6947', name: 'CelcomDigi', fullName: 'CelcomDigi Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '5296.KL', code: '5296', name: 'Mr DIY', fullName: 'MR D.I.Y. Group (M)', market: 'MY', currency: 'MYR' },
    { symbol: '4707.KL', code: '4707', name: 'Nestle MY', fullName: 'Nestle (Malaysia) Berhad', market: 'MY', currency: 'MYR' },
    { symbol: '3182.KL', code: '3182', name: 'Genting', fullName: 'Genting Berhad', market: 'MY', currency: 'MYR' },
    // US Market / Moomoo (USD)
    { symbol: 'NVDA', code: 'NVDA', name: 'NVIDIA', fullName: 'NVIDIA Corporation', market: 'US', currency: 'USD' },
    { symbol: 'AAPL', code: 'AAPL', name: 'Apple', fullName: 'Apple Inc.', market: 'US', currency: 'USD' },
    { symbol: 'MSFT', code: 'MSFT', name: 'Microsoft', fullName: 'Microsoft Corporation', market: 'US', currency: 'USD' },
    { symbol: 'GOOGL', code: 'GOOGL', name: 'Alphabet', fullName: 'Alphabet Inc. (Google)', market: 'US', currency: 'USD' },
    { symbol: 'AMZN', code: 'AMZN', name: 'Amazon', fullName: 'Amazon.com, Inc.', market: 'US', currency: 'USD' },
    { symbol: 'META', code: 'META', name: 'Meta', fullName: 'Meta Platforms, Inc.', market: 'US', currency: 'USD' },
    { symbol: 'TSLA', code: 'TSLA', name: 'Tesla', fullName: 'Tesla, Inc.', market: 'US', currency: 'USD' },
    { symbol: 'VOO', code: 'VOO', name: 'Vanguard S&P 500', fullName: 'Vanguard S&P 500 ETF', market: 'US', currency: 'USD' },
    { symbol: 'SPY', code: 'SPY', name: 'SPDR S&P 500', fullName: 'SPDR S&P 500 ETF Trust', market: 'US', currency: 'USD' },
    { symbol: 'QQQ', code: 'QQQ', name: 'Invesco QQQ', fullName: 'Invesco QQQ Trust (Nasdaq-100)', market: 'US', currency: 'USD' },
    { symbol: 'AMD', code: 'AMD', name: 'AMD', fullName: 'Advanced Micro Devices', market: 'US', currency: 'USD' },
    { symbol: 'TSM', code: 'TSM', name: 'TSMC', fullName: 'Taiwan Semiconductor', market: 'US', currency: 'USD' },
    { symbol: 'PLTR', code: 'PLTR', name: 'Palantir', fullName: 'Palantir Technologies', market: 'US', currency: 'USD' }
  ];

  let customStorage = null;
  let cloudClient = null;
  let cloudUserId = null;
  let cloudDisabled = false;

  function setStorage(storage) {
    customStorage = storage || null;
  }

  function getStorage() {
    if (customStorage) return customStorage;
    try {
      if (root && root.localStorage) return root.localStorage;
      if (typeof localStorage !== 'undefined') return localStorage;
    } catch (_) { }
    return null;
  }

  function round2(v) {
    const n = Number(v);
    return Number.isFinite(n) ? Math.round(n * 100) / 100 : 0;
  }

  function round4(v) {
    const n = Number(v);
    return Number.isFinite(n) ? Math.round(n * 10000) / 10000 : 0;
  }

  function round6(v) {
    const n = Number(v);
    return Number.isFinite(n) ? Math.round(n * 1000000) / 1000000 : 0;
  }

  /**
   * Safe recursive-descent arithmetic evaluator (no eval / no Function).
   * Supports +, -, *, /, parentheses, decimals, and unary +/-.
   */
  function evaluateCalc(rawInput) {
    const raw = String(rawInput == null ? '' : rawInput).trim();
    if (!raw || raw.length > 100) return NaN;
    const expr = raw
      .replace(/[×xX]/g, '*')
      .replace(/÷/g, '/')
      .replace(/[−–—]/g, '-')
      .replace(/,/g, '')
      .replace(/\s+/g, '');
    if (!expr || !/^[0-9+\-*/().]+$/.test(expr)) return NaN;
    let pos = 0;
    function peek() { return pos < expr.length ? expr[pos] : ''; }
    function parseNumber() {
      const start = pos;
      let dots = 0;
      while (pos < expr.length && /[0-9.]/.test(expr[pos])) {
        if (expr[pos] === '.') { dots += 1; if (dots > 1) throw new Error('bad'); }
        pos += 1;
      }
      const tok = expr.slice(start, pos);
      if (!tok || tok === '.') throw new Error('bad');
      const v = Number(tok);
      if (!Number.isFinite(v)) throw new Error('bad');
      return v;
    }
    function parsePrimary() {
      if (peek() === '(') {
        pos += 1;
        const inner = parseExpr();
        if (peek() !== ')') throw new Error('bad');
        pos += 1;
        return inner;
      }
      return parseNumber();
    }
    function parseFactor() {
      if (peek() === '+') { pos += 1; return parseFactor(); }
      if (peek() === '-') { pos += 1; return -parseFactor(); }
      return parsePrimary();
    }
    function parseTerm() {
      let left = parseFactor();
      while (pos < expr.length) {
        const op = peek();
        if (op !== '*' && op !== '/') break;
        pos += 1;
        const right = parseFactor();
        if (op === '*') left *= right;
        else { if (Math.abs(right) < 1e-12) throw new Error('bad'); left /= right; }
        if (!Number.isFinite(left)) throw new Error('bad');
      }
      return left;
    }
    function parseExpr() {
      let left = parseTerm();
      while (pos < expr.length) {
        const op = peek();
        if (op !== '+' && op !== '-') break;
        pos += 1;
        const right = parseTerm();
        left = op === '+' ? left + right : left - right;
        if (!Number.isFinite(left)) throw new Error('bad');
      }
      return left;
    }
    try {
      const value = parseExpr();
      if (pos !== expr.length || !Number.isFinite(value)) return NaN;
      return round4(value);
    } catch (_) {
      return NaN;
    }
  }

  function isValidUUID(id) {
    return typeof id === 'string' && UUID_REGEX.test(id);
  }

  function isMissingTableError(error) {
    if (!error) return false;
    const code = String(error.code || '');
    const msg = String(error.message || '').toLowerCase();
    return code === '42P01' || code === 'PGRST205' || msg.includes('does not exist') || msg.includes('could not find the table');
  }

  function configureCloud(client, userId) {
    if (cloudClient !== client || cloudUserId !== userId) {
      cloudDisabled = false;
    }
    cloudClient = client || null;
    cloudUserId = isValidUUID(userId) ? userId : null;
  }

  function canSyncCloud() {
    return Boolean(!cloudDisabled && cloudClient && isValidUUID(cloudUserId));
  }

  function safeCloudCall(promiseFn) {
    if (!canSyncCloud()) return;
    try {
      const p = promiseFn(cloudClient, cloudUserId);
      if (p && typeof p.then === 'function') {
        p.then(function (res) {
          if (res && res.error && isMissingTableError(res.error)) {
            cloudDisabled = true;
          }
        }).catch(function () { });
      }
    } catch (_) { }
  }

  function pad2(n) {
    return String(n).padStart(2, '0');
  }

  function formatYmd(d) {
    return d.getUTCFullYear() + '-' + pad2(d.getUTCMonth() + 1) + '-' + pad2(d.getUTCDate());
  }

  function getLatestMyt7pmSlot(now) {
    const dateObj = now instanceof Date ? now : new Date(now || Date.now());
    const myt = new Date(dateObj.getTime() + MYT_OFFSET_MS);
    const slotDate = new Date(myt.getTime());
    if (myt.getUTCHours() < 19) {
      slotDate.setUTCDate(slotDate.getUTCDate() - 1);
    }
    return formatYmd(slotDate) + ' 19:00 MYT';
  }

  function getNextMyt7pmSlot(now) {
    const dateObj = now instanceof Date ? now : new Date(now || Date.now());
    const myt = new Date(dateObj.getTime() + MYT_OFFSET_MS);
    const slotDate = new Date(myt.getTime());
    if (myt.getUTCHours() >= 19) {
      slotDate.setUTCDate(slotDate.getUTCDate() + 1);
    }
    const isoUtcMs = Date.UTC(
      slotDate.getUTCFullYear(),
      slotDate.getUTCMonth(),
      slotDate.getUTCDate(),
      11, 0, 0, 0
    );
    return {
      slot: formatYmd(slotDate) + ' 19:00 MYT',
      iso: new Date(isoUtcMs).toISOString(),
      msUntil: Math.max(0, isoUtcMs - dateObj.getTime())
    };
  }

  function sanitizeUserKey(rawKey) {
    const storage = getStorage();
    let key = rawKey;
    if (!key && storage) {
      try {
        key = storage.getItem('finwise_user_email') || storage.getItem('finwise_user_id') || 'default_user';
      } catch (_) {
        key = 'default_user';
      }
    }
    const clean = String(key || 'default_user').toLowerCase().trim().replace(/[^a-z0-9]/g, '_');
    return clean || 'default_user';
  }

  function getStorageKey(userKey) {
    return STORAGE_PREFIX + sanitizeUserKey(userKey);
  }

  function normalizeSymbol(rawSymbol, market) {
    let sym = String(rawSymbol || '').trim().toUpperCase().replace(/\s+/g, '');
    if (!sym) return '';
    if (/^\d{4}$/.test(sym) && (!market || String(market).toUpperCase() === 'MY')) {
      sym = sym + '.KL';
    }
    if (/^\d{4}\.KLSE$/.test(sym)) {
      sym = sym.replace(/\.KLSE$/, '.KL');
    }
    return sym;
  }

  function inferMarketAndCurrency(symbol, explicitMarket, explicitCurrency) {
    const sym = normalizeSymbol(symbol, explicitMarket);
    let market = String(explicitMarket || '').toUpperCase();
    if (market !== 'MY' && market !== 'US' && market !== 'OTHER') {
      market = sym.endsWith('.KL') ? 'MY' : 'US';
    }
    let currency = String(explicitCurrency || '').toUpperCase();
    if (!currency) {
      currency = market === 'MY' ? 'MYR' : 'USD';
    }
    return { symbol: sym, market: market, currency: currency };
  }

  function searchCatalog(query, marketFilter) {
    const q = String(query || '').trim().toLowerCase();
    const mf = String(marketFilter || '').toUpperCase();
    return POPULAR_STOCKS.filter(function (item) {
      if (mf === 'MY' && item.market !== 'MY') return false;
      if (mf === 'US' && item.market !== 'US') return false;
      if (!q) return true;
      return item.name.toLowerCase().includes(q) ||
        item.fullName.toLowerCase().includes(q) ||
        item.symbol.toLowerCase().includes(q) ||
        item.code.toLowerCase().includes(q);
    }).slice(0, 8);
  }

  function normalizeHolding(raw) {
    if (!raw || typeof raw !== 'object') return null;
    const info = inferMarketAndCurrency(raw.symbol, raw.market, raw.currency);
    const qty = Number(raw.quantity);
    const avg = Number(raw.avgCost != null ? raw.avgCost : raw.avg_cost);
    if (!info.symbol || !Number.isFinite(qty) || qty <= 0 || !Number.isFinite(avg) || avg < 0) {
      return null;
    }
    const lastCloseRaw = raw.lastClosePrice != null ? raw.lastClosePrice : raw.last_close_price;
    const prevCloseRaw = raw.previousClose != null ? raw.previousClose : raw.previous_close;
    const lastClose = lastCloseRaw != null && Number(lastCloseRaw) > 0 ? round4(lastCloseRaw) : null;
    const prevClose = prevCloseRaw != null && Number(prevCloseRaw) > 0 ? round4(prevCloseRaw) : null;
    const catalogMatch = POPULAR_STOCKS.find(function (s) { return s.symbol === info.symbol; });
    return {
      id: String(raw.id || generateId()),
      symbol: info.symbol,
      name: String(raw.name || (catalogMatch ? catalogMatch.name : info.symbol)).trim().slice(0, 100),
      market: info.market,
      platform: String(raw.platform || 'Moomoo').trim().slice(0, 40) || 'Moomoo',
      currency: info.currency,
      quantity: round6(qty),
      avgCost: round4(avg),
      lastClosePrice: lastClose,
      previousClose: prevClose,
      lastSyncedSlot: raw.lastSyncedSlot || raw.last_synced_slot || null,
      lastSyncedAt: raw.lastSyncedAt || raw.last_synced_at || null,
      updatedAt: String(raw.updatedAt || raw.updated_at || new Date().toISOString())
    };
  }

  function normalizeState(raw) {
    const base = raw && typeof raw === 'object' ? raw : {};
    const holdings = Array.isArray(base.holdings)
      ? base.holdings.map(normalizeHolding).filter(Boolean)
      : [];
    const fx = Number(base.usdMyr);
    return {
      holdings: holdings,
      usdMyr: Number.isFinite(fx) && fx > 1 && fx < 15 ? round4(fx) : DEFAULT_USD_MYR,
      lastSyncedSlot: base.lastSyncedSlot || null,
      lastSyncedAt: base.lastSyncedAt || null,
      provider: base.provider || 'yahoo_eod',
      apiKeyConfigured: Boolean(base.apiKeyConfigured)
    };
  }

  function loadState(userKey) {
    const storage = getStorage();
    if (!storage) return normalizeState({});
    try {
      const raw = storage.getItem(getStorageKey(userKey));
      if (!raw) return normalizeState({});
      return normalizeState(JSON.parse(raw));
    } catch (_) {
      return normalizeState({});
    }
  }

  function saveState(state, userKey) {
    const clean = normalizeState(state);
    const storage = getStorage();
    if (!storage) return clean;
    try {
      storage.setItem(getStorageKey(userKey), JSON.stringify(clean));
    } catch (_) { }
    return clean;
  }

  function generateId() {
    if (root && root.crypto && typeof root.crypto.randomUUID === 'function') {
      return 'inv_' + root.crypto.randomUUID().slice(0, 8);
    }
    return 'inv_' + Date.now().toString(36) + '_' + Math.random().toString(36).slice(2, 6);
  }

  function toCloudRow(holding, userId) {
    return {
      id: holding.id,
      user_id: userId,
      symbol: holding.symbol,
      name: holding.name,
      market: holding.market,
      platform: holding.platform,
      currency: holding.currency,
      quantity: holding.quantity,
      avg_cost: holding.avgCost,
      last_close_price: holding.lastClosePrice,
      previous_close: holding.previousClose,
      last_synced_slot: holding.lastSyncedSlot,
      last_synced_at: holding.lastSyncedAt
    };
  }

  function cloudUpsertHolding(holding) {
    if (!holding || !holding.id) return;
    safeCloudCall(function (client, userId) {
      return client.from('investment_holdings').upsert(toCloudRow(holding, userId));
    });
  }

  function cloudDeleteHolding(holdingId) {
    if (!holdingId) return;
    safeCloudCall(function (client, userId) {
      return client.from('investment_holdings').delete().eq('id', String(holdingId)).eq('user_id', userId);
    });
  }

  async function syncFromSupabase(client, userId, userKey) {
    if (client || userId) configureCloud(client, userId);
    if (!canSyncCloud()) return { synced: false, reason: 'unavailable' };
    try {
      const res = await cloudClient
        .from('investment_holdings')
        .select('id, symbol, name, market, platform, currency, quantity, avg_cost, last_close_price, previous_close, last_synced_slot, last_synced_at, updated_at')
        .eq('user_id', cloudUserId);
      if (isMissingTableError(res && res.error)) {
        cloudDisabled = true;
        return { synced: false, reason: 'table_missing' };
      }
      if (res && res.error) return { synced: false, reason: 'error' };

      const local = loadState(userKey);
      const cloudRows = Array.isArray(res.data) ? res.data : [];
      const map = new Map();
      cloudRows.forEach(function (row) {
        const h = normalizeHolding(row);
        if (h) map.set(h.id, h);
      });

      const localToPush = [];
      local.holdings.forEach(function (h) {
        if (!map.has(h.id)) {
          map.set(h.id, h);
          localToPush.push(toCloudRow(h, cloudUserId));
        }
      });

      saveState({
        holdings: Array.from(map.values()),
        usdMyr: local.usdMyr,
        lastSyncedSlot: local.lastSyncedSlot,
        lastSyncedAt: local.lastSyncedAt,
        provider: local.provider,
        apiKeyConfigured: local.apiKeyConfigured
      }, userKey);

      if (localToPush.length > 0) {
        await cloudClient.from('investment_holdings').upsert(localToPush);
      }

      return { synced: true, count: map.size, pushed: localToPush.length };
    } catch (_) {
      return { synced: false, reason: 'network_error' };
    }
  }

  function getHoldings(userKey) {
    return loadState(userKey).holdings;
  }

  function getHoldingById(id, userKey) {
    return loadState(userKey).holdings.find(function (h) { return h.id === String(id); }) || null;
  }

  function addHolding(input, userKey) {
    const holding = normalizeHolding(input);
    if (!holding) {
      throw new Error('Please enter a valid stock symbol, quantity (> 0), and average price.');
    }
    const state = loadState(userKey);
    state.holdings.unshift(holding);
    saveState(state, userKey);
    cloudUpsertHolding(holding);
    return holding;
  }

  function updateHolding(id, patch, userKey) {
    const state = loadState(userKey);
    const idStr = String(id || '');
    const idx = state.holdings.findIndex(function (h) { return h.id === idStr; });
    if (idx === -1) return null;
    const prev = state.holdings[idx];
    const updated = normalizeHolding({
      id: prev.id,
      symbol: patch.symbol !== undefined ? patch.symbol : prev.symbol,
      name: patch.name !== undefined ? patch.name : prev.name,
      market: patch.market !== undefined ? patch.market : prev.market,
      platform: patch.platform !== undefined ? patch.platform : prev.platform,
      currency: patch.currency !== undefined ? patch.currency : prev.currency,
      quantity: patch.quantity !== undefined ? patch.quantity : prev.quantity,
      avgCost: patch.avgCost !== undefined ? patch.avgCost : prev.avgCost,
      lastClosePrice: patch.lastClosePrice !== undefined ? patch.lastClosePrice : prev.lastClosePrice,
      previousClose: patch.previousClose !== undefined ? patch.previousClose : prev.previousClose,
      lastSyncedSlot: patch.lastSyncedSlot !== undefined ? patch.lastSyncedSlot : prev.lastSyncedSlot,
      lastSyncedAt: patch.lastSyncedAt !== undefined ? patch.lastSyncedAt : prev.lastSyncedAt
    });
    if (!updated) throw new Error('Invalid holding details.');
    updated.updatedAt = new Date().toISOString();
    state.holdings[idx] = updated;
    saveState(state, userKey);
    cloudUpsertHolding(updated);
    return updated;
  }

  function buyMoreHolding(id, addedQty, buyPrice, userKey) {
    const addQ = Number(addedQty);
    const addP = Number(buyPrice);
    if (!Number.isFinite(addQ) || addQ <= 0 || !Number.isFinite(addP) || addP < 0) {
      throw new Error('Enter valid additional quantity (> 0) and buy price.');
    }
    const existing = getHoldingById(id, userKey);
    if (!existing) return null;
    const newQty = round6(existing.quantity + addQ);
    const newAvg = round4(((existing.quantity * existing.avgCost) + (addQ * addP)) / newQty);
    return updateHolding(existing.id, { quantity: newQty, avgCost: newAvg }, userKey);
  }

  function deleteHolding(id, userKey) {
    const state = loadState(userKey);
    const idStr = String(id || '');
    const next = state.holdings.filter(function (h) { return h.id !== idStr; });
    if (next.length === state.holdings.length) return false;
    state.holdings = next;
    saveState(state, userKey);
    cloudDeleteHolding(idStr);
    return true;
  }

  function applyQuotes(payload, userKey) {
    const state = loadState(userKey);
    const quotes = payload && payload.quotes && typeof payload.quotes === 'object' ? payload.quotes : {};
    const slot = (payload && payload.slot) || getLatestMyt7pmSlot();
    const fetchedAt = (payload && payload.fetchedAt) || new Date().toISOString();
    if (payload && Number(payload.usdMyr) > 1 && Number(payload.usdMyr) < 15) {
      state.usdMyr = round4(payload.usdMyr);
    }
    if (payload && payload.provider) state.provider = String(payload.provider);
    if (payload && typeof payload.apiKeyConfigured === 'boolean') state.apiKeyConfigured = payload.apiKeyConfigured;
    state.lastSyncedSlot = slot;
    state.lastSyncedAt = fetchedAt;

    let updatedCount = 0;
    state.holdings = state.holdings.map(function (h) {
      const q = quotes[h.symbol];
      if (!q || !(Number(q.price) > 0)) return h;
      updatedCount += 1;
      const next = Object.assign({}, h, {
        lastClosePrice: round4(q.price),
        previousClose: Number(q.previousClose) > 0 ? round4(q.previousClose) : round4(q.price),
        lastSyncedSlot: slot,
        lastSyncedAt: fetchedAt,
        updatedAt: fetchedAt
      });
      cloudUpsertHolding(next);
      return next;
    });

    saveState(state, userKey);
    return { updatedCount: updatedCount, slot: slot, usdMyr: state.usdMyr, state: state };
  }

  function shouldAutoSync(stateOrUserKey, now) {
    const state = (stateOrUserKey && typeof stateOrUserKey === 'object')
      ? normalizeState(stateOrUserKey)
      : loadState(stateOrUserKey);
    if (state.holdings.length === 0) return false;
    const latestSlot = getLatestMyt7pmSlot(now);
    if (state.lastSyncedSlot !== latestSlot) return true;
    return state.holdings.some(function (h) { return !(Number(h.lastClosePrice) > 0); });
  }

  function computeHoldingMetrics(holding, usdMyr) {
    const fx = Number(usdMyr) > 1 ? Number(usdMyr) : DEFAULT_USD_MYR;
    const isUsd = String(holding.currency || '').toUpperCase() === 'USD';
    const rate = isUsd ? fx : 1;
    const hasQuote = Number(holding.lastClosePrice) > 0;
    const currentPrice = hasQuote ? Number(holding.lastClosePrice) : Number(holding.avgCost);
    const prevClose = Number(holding.previousClose) > 0 ? Number(holding.previousClose) : currentPrice;

    const costLocal = round2(holding.quantity * holding.avgCost);
    const marketValueLocal = round2(holding.quantity * currentPrice);
    const pnlLocal = round2(marketValueLocal - costLocal);
    const pnlPct = costLocal > 0 ? round2((pnlLocal / costLocal) * 100) : 0;

    const dayChangePerShare = hasQuote ? round4(currentPrice - prevClose) : 0;
    const dayChangeLocal = round2(holding.quantity * dayChangePerShare);
    const dayChangePct = (hasQuote && prevClose > 0) ? round2((dayChangePerShare / prevClose) * 100) : 0;

    return {
      hasQuote: hasQuote,
      currentPrice: round4(currentPrice),
      previousClose: round4(prevClose),
      costLocal: costLocal,
      marketValueLocal: marketValueLocal,
      pnlLocal: pnlLocal,
      pnlPct: pnlPct,
      costMyr: round2(costLocal * rate),
      marketValueMyr: round2(marketValueLocal * rate),
      pnlMyr: round2(pnlLocal * rate),
      dayChangeLocal: dayChangeLocal,
      dayChangeMyr: round2(dayChangeLocal * rate),
      dayChangePct: dayChangePct,
      fxRate: rate
    };
  }

  function computePortfolioSummary(holdings, usdMyr) {
    const list = Array.isArray(holdings) ? holdings : [];
    const fx = Number(usdMyr) > 1 ? Number(usdMyr) : DEFAULT_USD_MYR;
    let totalValueMyr = 0;
    let totalCostMyr = 0;
    let totalDayChangeMyr = 0;
    const enriched = list.map(function (h) {
      const m = computeHoldingMetrics(h, fx);
      totalValueMyr = round2(totalValueMyr + m.marketValueMyr);
      totalCostMyr = round2(totalCostMyr + m.costMyr);
      totalDayChangeMyr = round2(totalDayChangeMyr + m.dayChangeMyr);
      return Object.assign({}, h, { metrics: m });
    });
    const totalPnlMyr = round2(totalValueMyr - totalCostMyr);
    const totalPnlPct = totalCostMyr > 0 ? round2((totalPnlMyr / totalCostMyr) * 100) : 0;
    const prevValueMyr = round2(totalValueMyr - totalDayChangeMyr);
    const totalDayChangePct = prevValueMyr > 0 ? round2((totalDayChangeMyr / prevValueMyr) * 100) : 0;
    return {
      usdMyr: fx,
      holdingsCount: list.length,
      totalValueMyr: totalValueMyr,
      totalCostMyr: totalCostMyr,
      totalPnlMyr: totalPnlMyr,
      totalPnlPct: totalPnlPct,
      totalDayChangeMyr: totalDayChangeMyr,
      totalDayChangePct: totalDayChangePct,
      holdings: enriched
    };
  }

  return {
    STORAGE_PREFIX: STORAGE_PREFIX,
    DEFAULT_USD_MYR: DEFAULT_USD_MYR,
    POPULAR_STOCKS: POPULAR_STOCKS,
    evaluateCalc: evaluateCalc,
    setStorage: setStorage,
    configureCloud: configureCloud,
    syncFromSupabase: syncFromSupabase,
    getStorageKey: getStorageKey,
    getLatestMyt7pmSlot: getLatestMyt7pmSlot,
    getNextMyt7pmSlot: getNextMyt7pmSlot,
    normalizeSymbol: normalizeSymbol,
    searchCatalog: searchCatalog,
    loadState: loadState,
    saveState: saveState,
    getHoldings: getHoldings,
    getHoldingById: getHoldingById,
    addHolding: addHolding,
    updateHolding: updateHolding,
    buyMoreHolding: buyMoreHolding,
    deleteHolding: deleteHolding,
    applyQuotes: applyQuotes,
    shouldAutoSync: shouldAutoSync,
    computeHoldingMetrics: computeHoldingMetrics,
    computePortfolioSummary: computePortfolioSummary
  };
});
