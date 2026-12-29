const test = require('node:test');
const assert = require('node:assert/strict');

const reconcileAi = require('../api/reconcile-ai');
const marketEod = require('../api/market-eod');

function createRes() {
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

test('reconcile-ai rejects GET (405) and invalid body/fields (400)', async () => {
  const getRes = createRes();
  await reconcileAi({ method: 'GET' }, getRes);
  assert.equal(getRes.statusCode, 405);

  const badBody = createRes();
  await reconcileAi({ method: 'POST', body: [] }, badBody);
  assert.equal(badBody.statusCode, 400);

  const missingBal = createRes();
  await reconcileAi({ method: 'POST', body: { accountName: 'TNG eWallet' } }, missingBal);
  assert.equal(missingBal.statusCode, 400);
});

test('reconcile-ai detects exact discrepancy, reimbursement match, duplicate entry, and returns disclaimer', async () => {
  const res = createRes();
  await reconcileAi({
    method: 'POST',
    body: {
      accountName: 'TNG eWallet',
      ledgerBalance: 100.0,
      actualBalance: 129.0,
      currency: 'RM',
      pendingReimbursements: [{ title: 'Dinner Group Bill', pendingAmount: 29.0 }],
      recentTransactions: [
        { title: 'Coffee', amount: 12.0, date: '2026-12-28', accountName: 'TNG eWallet' },
        { title: 'Coffee', amount: 12.0, date: '2026-12-28', accountName: 'TNG eWallet' }
      ],
      transfers: [{ fromAccount: 'MAE', toAccount: 'TNG eWallet', amount: 50.0 }]
    }
  }, res);

  assert.equal(res.statusCode, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.matched, false);
  assert.equal(res.body.discrepancy, 29.0);
  assert.ok(res.body.clues.some(c => c.category === 'reimbursement' && c.confidence === 'high'));
  assert.ok(res.body.clues.some(c => c.category === 'duplicate_entry'));
  assert.equal(res.body.disclaimer, reconcileAi.DISCLAIMER);
});

test('market-eod validates symbols and returns EOD quotes, FX rate, caching, and partial resilience', async () => {
  marketEod._clearCache();
  const badRes = createRes();
  await marketEod({ method: 'POST', body: { symbols: [] } }, badRes);
  assert.equal(badRes.statusCode, 400);

  const originalFetch = global.fetch;
  let fetchCalls = 0;
  global.fetch = async (url) => {
    fetchCalls++;
    const s = String(url);
    if (s.includes('AAPL')) {
      return {
        ok: true,
        async json() {
          return {
            chart: {
              result: [{
                meta: {
                  shortName: 'Apple Inc.',
                  currency: 'USD',
                  regularMarketPrice: 230.5,
                  chartPreviousClose: 225.0,
                  marketState: 'CLOSED',
                  regularMarketTime: 1766955600
                },
                indicators: { quote: [{ close: [224.0, 225.0, 230.5] }] }
              }]
            }
          };
        }
      };
    }
    if (s.includes('MYR%3DX')) {
      return {
        ok: true,
        async json() {
          return {
            chart: {
              result: [{
                meta: { currency: 'MYR', regularMarketPrice: 4.48, chartPreviousClose: 4.46 },
                indicators: { quote: [{ close: [4.46, 4.48] }] }
              }]
            }
          };
        }
      };
    }
    return { ok: false, status: 404 };
  };

  try {
    const res1 = createRes();
    await marketEod({ method: 'POST', body: { symbols: ['aapl', 'BADSYM'] } }, res1);
    assert.equal(res1.statusCode, 200);
    assert.equal(res1.body.success, true);
    assert.equal(res1.body.fxRates.USD_MYR, 4.48);

    const aapl = res1.body.quotes.find(q => q.symbol === 'AAPL');
    const bad = res1.body.quotes.find(q => q.symbol === 'BADSYM');
    assert.equal(aapl.ok, true);
    assert.equal(aapl.closePrice, 230.5);
    assert.equal(aapl.previousClose, 225);
    assert.equal(aapl.change, 5.5);
    assert.equal(bad.ok, false);

    // Second call should hit cache for AAPL & MYR=X
    const prevCalls = fetchCalls;
    const res2 = createRes();
    await marketEod({ method: 'POST', body: { symbols: ['AAPL'] } }, res2);
    assert.equal(res2.statusCode, 200);
    assert.equal(res2.body.cachedCount, 1);
    assert.equal(fetchCalls, prevCalls);
  } finally {
    global.fetch = originalFetch;
  }
});
