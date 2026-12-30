const test = require('node:test');
const assert = require('node:assert/strict');
const investingApi = require('../api/investing-eod.js');
const FinWiseInvesting = require('../investing.js');

function createMemoryStorage(initial = {}) {
  const store = new Map(Object.entries(initial));
  return {
    getItem(k) { return store.has(k) ? store.get(k) : null; },
    setItem(k, v) { store.set(k, String(v)); },
    removeItem(k) { store.delete(k); }
  };
}

function createMockRes() {
  return {
    statusCode: 200,
    headers: {},
    body: null,
    setHeader(k, v) { this.headers[k] = v; },
    status(code) { this.statusCode = code; return this; },
    json(payload) { this.body = payload; return this; },
    end() { return this; }
  };
}

test('7:00 PM MYT slot calculation switches accurately at 19:00 UTC+8', () => {
  // 2026-12-30 14:15 MYT = 2026-12-30T06:15:00Z (before 7 PM MYT)
  const before = new Date('2026-12-30T06:15:00Z');
  assert.equal(investingApi.getLatestMyt7pmSlot(before), '2026-12-29 19:00 MYT');
  assert.equal(investingApi.getNextMyt7pmSlot(before).slot, '2026-12-30 19:00 MYT');

  // 2026-12-30 19:05 MYT = 2026-12-30T11:05:00Z (after 7 PM MYT)
  const after = new Date('2026-12-30T11:05:00Z');
  assert.equal(investingApi.getLatestMyt7pmSlot(after), '2026-12-30 19:00 MYT');
  assert.equal(investingApi.getNextMyt7pmSlot(after).slot, '2026-12-31 19:00 MYT');
});

test('symbol normalization and provider mapping handle Bursa Malaysia & US symbols', () => {
  assert.equal(investingApi.normalizeSymbol('1155', 'MY'), '1155.KL');
  assert.equal(investingApi.normalizeSymbol('1155.KLSE'), '1155.KL');
  assert.equal(investingApi.normalizeSymbol('nvda'), 'NVDA');
  assert.equal(investingApi.toTwelveDataSymbol('1155.KL'), '1155:KLSE');
  assert.equal(investingApi.toTwelveDataSymbol('AAPL'), 'AAPL');
  assert.equal(investingApi.toEodhdSymbol('1155.KL'), '1155.KLSE');
  assert.equal(investingApi.toEodhdSymbol('VOO'), 'VOO.US');
});

test('api/investing-eod uses configured API key provider first and caches per 7PM slot', async () => {
  investingApi._clearCache();
  const prevKey = process.env.TWELVEDATA_API_KEY;
  process.env.TWELVEDATA_API_KEY = 'demo-test-key';
  const origFetch = global.fetch;
  let calls = 0;

  global.fetch = async (url) => {
    calls += 1;
    const u = String(url);
    if (u.includes('exchange_rate')) {
      return { ok: true, async json() { return { rate: '4.42' }; } };
    }
    assert.ok(u.includes('api.twelvedata.com/quote'));
    assert.ok(u.includes('1155%3AKLSE'));
    return {
      ok: true,
      async json() {
        return {
          name: 'Malayan Banking Berhad',
          close: '10.42',
          previous_close: '10.30',
          change: '0.12',
          percent_change: '1.17',
          currency: 'MYR',
          datetime: '2026-12-30'
        };
      }
    };
  };

  try {
    const res1 = createMockRes();
    await investingApi({ method: 'POST', body: { symbols: ['1155.KL'] }, query: {} }, res1);
    assert.equal(res1.statusCode, 200);
    assert.equal(res1.body.provider, 'twelvedata');
    assert.equal(res1.body.apiKeyConfigured, true);
    assert.equal(res1.body.usdMyr, 4.42);
    assert.equal(res1.body.quotes['1155.KL'].price, 10.42);
    assert.equal(res1.body.quotes['1155.KL'].cached, false);

    const callsAfterFirst = calls;
    const res2 = createMockRes();
    await investingApi({ method: 'GET', query: { symbols: '1155.KL' } }, res2);
    assert.equal(res2.body.quotes['1155.KL'].cached, true);
    assert.equal(calls, callsAfterFirst);
  } finally {
    global.fetch = origFetch;
    if (prevKey === undefined) delete process.env.TWELVEDATA_API_KEY;
    else process.env.TWELVEDATA_API_KEY = prevKey;
    investingApi._clearCache();
  }
});

test('api/investing-eod falls back to Yahoo EOD when no API key is configured and rejects invalid methods', async () => {
  investingApi._clearCache();
  const prevTd = process.env.TWELVEDATA_API_KEY;
  const prevMk = process.env.MARKET_API_KEY;
  delete process.env.TWELVEDATA_API_KEY;
  delete process.env.MARKET_API_KEY;

  const badRes = createMockRes();
  await investingApi({ method: 'DELETE', query: {} }, badRes);
  assert.equal(badRes.statusCode, 405);

  const origFetch = global.fetch;
  global.fetch = async (url) => {
    const u = String(url);
    if (u.includes('MYR%3DX')) {
      return {
        ok: true,
        async json() {
          return { chart: { result: [{ meta: { regularMarketPrice: 4.40, chartPreviousClose: 4.38, currency: 'MYR' }, indicators: { quote: [{ close: [4.40] }] } }] } };
        }
      };
    }
    return {
      ok: true,
      async json() {
        return { chart: { result: [{ meta: { longName: 'Maybank', regularMarketPrice: 10.50, chartPreviousClose: 10.40, currency: 'MYR' }, indicators: { quote: [{ close: [10.40, 10.50] }] } }] } };
      }
    };
  };

  try {
    const res = createMockRes();
    await investingApi({ method: 'GET', query: { symbols: '1155.KL' } }, res);
    assert.equal(res.statusCode, 200);
    assert.equal(res.body.apiKeyConfigured, false);
    assert.equal(res.body.quotes['1155.KL'].source, 'yahoo_eod');
    assert.equal(res.body.quotes['1155.KL'].price, 10.50);
  } finally {
    global.fetch = origFetch;
    if (prevTd !== undefined) process.env.TWELVEDATA_API_KEY = prevTd;
    if (prevMk !== undefined) process.env.MARKET_API_KEY = prevMk;
    investingApi._clearCache();
  }
});

test('FinWiseInvesting supports Maybank add, Buy More weighted avg, USD/MYR P&L, and 7PM MYT auto-sync', () => {
  const storage = createMemoryStorage({ finwise_user_email: 'kwei@finwise.app' });
  FinWiseInvesting.setStorage(storage);

  const maybank = FinWiseInvesting.addHolding({
    symbol: '1155',
    name: 'Maybank',
    market: 'MY',
    platform: 'Moomoo',
    quantity: 500,
    avgCost: 10.00
  });
  assert.equal(maybank.symbol, '1155.KL');
  assert.equal(maybank.currency, 'MYR');
  assert.equal(FinWiseInvesting.shouldAutoSync(), true);

  // Buy 500 more @ 10.40 -> 1000 units @ weighted avg 10.20
  const updated = FinWiseInvesting.buyMoreHolding(maybank.id, 500, 10.40);
  assert.equal(updated.quantity, 1000);
  assert.equal(updated.avgCost, 10.2);

  // Add US stock NVDA: 2 units @ USD 120
  FinWiseInvesting.addHolding({
    symbol: 'NVDA',
    name: 'NVIDIA',
    market: 'US',
    platform: 'Moomoo',
    quantity: 2,
    avgCost: 120
  });

  FinWiseInvesting.applyQuotes({
    slot: '2026-12-30 19:00 MYT',
    usdMyr: 4.5,
    provider: 'yahoo_eod',
    quotes: {
      '1155.KL': { price: 10.50, previousClose: 10.40 },
      NVDA: { price: 130, previousClose: 125 }
    }
  });

  const state = FinWiseInvesting.loadState();
  const summary = FinWiseInvesting.computePortfolioSummary(state.holdings, state.usdMyr);
  // Maybank: 1000 * 10.50 = 10500 (cost 10200, pnl +300)
  // NVDA: 2 * 130 * 4.5 = 1170 (cost 2 * 120 * 4.5 = 1080, pnl +90)
  assert.equal(summary.totalCostMyr, 11280);
  assert.equal(summary.totalValueMyr, 11670);
  assert.equal(summary.totalPnlMyr, 390);
  assert.equal(FinWiseInvesting.shouldAutoSync(state, new Date('2026-12-30T11:30:00Z')), false);
  assert.equal(FinWiseInvesting.shouldAutoSync(state, new Date('2026-12-31T11:05:00Z')), true);
});

test('FinWiseInvesting syncFromSupabase merges cloud holdings and falls back gracefully on PGRST205', async () => {
  const storage = createMemoryStorage({ finwise_user_email: 'kwei@finwise.app' });
  FinWiseInvesting.setStorage(storage);

  const userId = '00000000-0000-4000-8000-000000000001';
  FinWiseInvesting.addHolding({ id: 'inv_local_1', symbol: '1155.KL', name: 'Maybank', market: 'MY', quantity: 100, avgCost: 10.1 });

  const pushed = [];
  const fakeClient = {
    from() {
      return {
        select() {
          return {
            async eq() {
              return {
                data: [{ id: 'inv_cloud_1', symbol: 'AAPL', name: 'Apple', market: 'US', currency: 'USD', quantity: 3, avg_cost: 210 }],
                error: null
              };
            }
          };
        },
        async upsert(rows) {
          pushed.push(...(Array.isArray(rows) ? rows : [rows]));
          return { error: null };
        },
        delete() {
          return { eq() { return { async eq() { return { error: null }; } }; } };
        }
      };
    }
  };

  const res = await FinWiseInvesting.syncFromSupabase(fakeClient, userId);
  assert.equal(res.synced, true);
  assert.equal(res.count, 2);
  assert.equal(res.pushed, 1);
  assert.equal(pushed[0].id, 'inv_local_1');

  const missingClient = {
    from() {
      return {
        select() {
          return {
            async eq() {
              return { data: null, error: { code: 'PGRST205', message: 'Could not find the table' } };
            }
          };
        }
      };
    }
  };
  const fb = await FinWiseInvesting.syncFromSupabase(missingClient, userId);
  assert.deepEqual(fb, { synced: false, reason: 'table_missing' });
});

test('FinWiseInvesting.evaluateCalc safely evaluates formulas without eval', () => {
  assert.equal(FinWiseInvesting.evaluateCalc('500+300'), 800);
  assert.equal(FinWiseInvesting.evaluateCalc('10.2*1.005'), 10.251);
  assert.equal(FinWiseInvesting.evaluateCalc('(100+50)/2'), 75);
  assert.ok(Number.isNaN(FinWiseInvesting.evaluateCalc('10/0')));
  assert.ok(Number.isNaN(FinWiseInvesting.evaluateCalc('alert(1)')));
});
