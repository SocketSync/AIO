const test = require('node:test');
const assert = require('node:assert/strict');

const login = require('../api/login');
const accounts = require('../api/accounts');
const config = require('../api/config');
const transactions = require('../api/transactions');
const version = require('../api/version');
const aiChat = require('../api/ai-chat');
const aiInsights = require('../api/ai-purchase-insights');
const scanReceipt = require('../api/scan-receipt');

function createRes() {
  return {
    statusCode: 200,
    headers: {},
    body: null,
    setHeader(k, v) {
      this.headers[k] = v;
    },
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(payload) {
      this.body = payload;
      return this;
    },
    end() {
      return this;
    }
  };
}

test('GET-only endpoints reject POST with 405 and allow GET with 200', () => {
  for (const handler of [accounts, config, transactions, version]) {
    const postRes = createRes();
    handler({ method: 'POST' }, postRes);
    assert.equal(postRes.statusCode, 405);
    assert.equal(postRes.body.code, 'METHOD_NOT_ALLOWED');

    const getRes = createRes();
    handler({ method: 'GET' }, getRes);
    assert.equal(getRes.statusCode, 200);
    assert.equal(getRes.body.success, true);
  }
});

test('POST /api/login validates method, body shape, email, and passwordHash', () => {
  const wrongMethod = createRes();
  login({ method: 'GET' }, wrongMethod);
  assert.equal(wrongMethod.statusCode, 405);

  const badBody = createRes();
  login({ method: 'POST', body: ['invalid'] }, badBody);
  assert.equal(badBody.statusCode, 400);
  assert.equal(badBody.body.code, 'INVALID_BODY');

  const badEmail = createRes();
  login({ method: 'POST', body: { email: 'not-an-email', passwordHash: 'abc' } }, badEmail);
  assert.equal(badEmail.statusCode, 400);
  assert.equal(badEmail.body.code, 'INVALID_EMAIL');

  const missingHash = createRes();
  login({ method: 'POST', body: { email: 'user@example.com' } }, missingHash);
  assert.equal(missingHash.statusCode, 400);
  assert.equal(missingHash.body.code, 'INVALID_PASSWORD_HASH');

  const validRes = createRes();
  login({
    method: 'POST',
    body: {
      email: 'demo@finwise-app.xyz',
      passwordHash: '989a2c9493e8051c86a809ae60c025b6fff7a79de475aa91ebac2e2b562fb322'
    }
  }, validRes);
  assert.equal(validRes.statusCode, 200);
  assert.equal(validRes.body.success, true);
});

test('POST /api/ai-chat validates shape, required messages array, and size', async () => {
  const badBody = createRes();
  await aiChat({ method: 'POST', body: 'hello' }, badBody);
  assert.equal(badBody.statusCode, 400);

  const emptyMsgs = createRes();
  await aiChat({ method: 'POST', body: { messages: [] } }, emptyMsgs);
  assert.equal(emptyMsgs.statusCode, 400);

  const tooManyMsgs = createRes();
  await aiChat({
    method: 'POST',
    body: { messages: Array.from({ length: 55 }, () => ({ role: 'user', text: 'hi' })) }
  }, tooManyMsgs);
  assert.equal(tooManyMsgs.statusCode, 400);

  const badCtx = createRes();
  await aiChat({
    method: 'POST',
    body: { messages: [{ role: 'user', text: 'hi' }], financialContext: [] }
  }, badCtx);
  assert.equal(badCtx.statusCode, 400);
});

test('POST /api/ai-purchase-insights validates shape, arrays, currency, and size', async () => {
  const badBody = createRes();
  await aiInsights({ method: 'POST', body: 123 }, badBody);
  assert.equal(badBody.statusCode, 400);

  const badTx = createRes();
  await aiInsights({ method: 'POST', body: { recentTransactions: 'nope' } }, badTx);
  assert.equal(badTx.statusCode, 400);

  const badCurrency = createRes();
  await aiInsights({ method: 'POST', body: { currency: 'THIS_IS_TOO_LONG' } }, badCurrency);
  assert.equal(badCurrency.statusCode, 400);

  const tooBig = createRes();
  await aiInsights({
    method: 'POST',
    body: { recentTransactions: [{ note: 'x'.repeat(270 * 1024) }] }
  }, tooBig);
  assert.equal(tooBig.statusCode, 413);
});

test('POST /api/scan-receipt validates body shape and categories/accounts arrays', async () => {
  const badBody = createRes();
  await scanReceipt({ method: 'POST', body: [] }, badBody);
  assert.equal(badBody.statusCode, 400);

  const badCats = createRes();
  await scanReceipt({ method: 'POST', body: { categories: 'Food' } }, badCats);
  assert.equal(badCats.statusCode, 400);

  const badMime = createRes();
  await scanReceipt({ method: 'POST', body: { mimeType: 'text/html' } }, badMime);
  assert.equal(badMime.statusCode, 400);
});
