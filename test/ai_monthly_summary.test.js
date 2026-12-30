const test = require('node:test');
const assert = require('node:assert/strict');
const handler = require('../api/ai-monthly-summary');

function createMockRes() {
  const res = {
    statusCode: 200,
    headers: {},
    body: null,
    ended: false,
    setHeader(k, v) { this.headers[k] = v; },
    status(code) { this.statusCode = code; return this; },
    json(payload) { this.body = payload; return this; },
    end() { this.ended = true; return this; }
  };
  return res;
}

test('AIO-230: rejects non-POST methods with 405', async () => {
  const res = createMockRes();
  await handler({ method: 'GET', body: {} }, res);
  assert.equal(res.statusCode, 405);
  assert.equal(res.body.code, 'METHOD_NOT_ALLOWED');
});

test('AIO-230: rejects invalid non-object body with 400', async () => {
  const res = createMockRes();
  await handler({ method: 'POST', body: 'not-json' }, res);
  assert.equal(res.statusCode, 400);
  assert.equal(res.body.code, 'INVALID_BODY');
});

test('AIO-230: handles empty month cleanly without calling Gemini', async () => {
  const res = createMockRes();
  await handler({
    method: 'POST',
    body: { month: '2026-12', transactions: [], currency: 'RM', monthlyBudget: 2500 }
  }, res);
  assert.equal(res.statusCode, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.source, 'empty-month');
  assert.equal(res.body.metrics.isEmpty, true);
  assert.equal(res.body.metrics.totalIncome, 0);
  assert.equal(res.body.metrics.totalExpenses, 0);
  assert.match(res.body.narrative.headline, /No Activity/i);
});

test('AIO-230: aggregates live monthly totals, net savings, and top category accurately', () => {
  const metrics = handler.aggregateMonthlyMetrics({
    month: '2026-12',
    currency: 'RM',
    monthlyBudget: 2500,
    transactions: [
      { type: 'income', amount: 5000, category: 'Salary', date: '2026-12-01' },
      { type: 'expense', amount: 420.5, category: 'Food & Dining', date: '2026-12-05' },
      { type: 'expense', amount: 180, category: 'Transportation', date: '2026-12-08' },
      { type: 'expense', amount: 99.5, category: 'Food & Dining', date: '2026-12-10' },
      { type: 'expense', amount: 999, category: 'Shopping', date: '2026-11-29' }
    ]
  });

  assert.equal(metrics.isEmpty, false);
  assert.equal(metrics.transactionCount, 4);
  assert.equal(metrics.totalIncome, 5000);
  assert.equal(metrics.totalExpenses, 700);
  assert.equal(metrics.netSavings, 4300);
  assert.equal(metrics.savingsRate, 86);
  assert.equal(metrics.topCategory, 'Food & Dining');
  assert.equal(metrics.topCategoryAmount, 520);
});

test('AIO-230: falls back gracefully when GEMINI_API_KEY is absent', async () => {
  const prevKey = process.env.GEMINI_API_KEY;
  delete process.env.GEMINI_API_KEY;
  try {
    const res = createMockRes();
    await handler({
      method: 'POST',
      body: {
        month: '2026-12',
        currency: 'RM',
        monthlyBudget: 2500,
        transactions: [
          { type: 'income', amount: 4000, category: 'Salary', date: '2026-12-01' },
          { type: 'expense', amount: 1200, category: 'Groceries', date: '2026-12-04' }
        ]
      }
    }, res);
    assert.equal(res.statusCode, 200);
    assert.equal(res.body.success, true);
    assert.equal(res.body.degraded, true);
    assert.equal(res.body.metrics.netSavings, 2800);
    assert.equal(res.body.metrics.topCategory, 'Groceries');
    assert.ok(res.body.narrative.summary.includes('Groceries'));
  } finally {
    if (prevKey !== undefined) process.env.GEMINI_API_KEY = prevKey;
  }
});
