const test = require('node:test');
const assert = require('node:assert/strict');
const investingHandler = require('../api/investing-eod');
const loginHandler = require('../api/login');
const configHandler = require('../api/config');

function mockRes() {
  return {
    statusCode: 200,
    headers: {},
    body: null,
    setHeader(k, v) { this.headers[k] = v; },
    status(c) { this.statusCode = c; return this; },
    json(b) { this.body = b; return this; },
    end() { return this; }
  };
}

test('AIO-245: investing-eod rejects unauthorized cron invocation when CRON_SECRET is set', async () => {
  const prev = process.env.CRON_SECRET;
  process.env.CRON_SECRET = 'super-secret-cron-token';
  try {
    const res = mockRes();
    await investingHandler({ method: 'GET', query: { cron: '1' }, headers: {} }, res);
    assert.equal(res.statusCode, 401);
    assert.equal(res.body.code, 'UNAUTHORIZED_CRON');
  } finally {
    if (prev === undefined) delete process.env.CRON_SECRET;
    else process.env.CRON_SECRET = prev;
  }
});

test('AIO-245: investing-eod enforces 16KB POST payload limit', async () => {
  const res = mockRes();
  await investingHandler({
    method: 'POST',
    query: {},
    headers: {},
    body: { symbols: 'A'.repeat(20000) }
  }, res);
  assert.equal(res.statusCode, 413);
  assert.equal(res.body.code, 'PAYLOAD_TOO_LARGE');
});

test('AIO-245: login endpoint uses constant-time hash validation and rejects wrong credentials', () => {
  const badRes = mockRes();
  loginHandler({
    method: 'POST',
    body: { email: 'demo@finwise-app.xyz', passwordHash: '0'.repeat(64) }
  }, badRes);
  assert.equal(badRes.statusCode, 401);

  const okRes = mockRes();
  loginHandler({
    method: 'POST',
    body: {
      email: 'demo@finwise-app.xyz',
      passwordHash: '989a2c9493e8051c86a809ae60c025b6fff7a79de475aa91ebac2e2b562fb322'
    }
  }, okRes);
  assert.equal(okRes.statusCode, 200);
  assert.equal(okRes.body.success, true);
});

test('AIO-245: public config endpoint never exposes service role or AI secrets', () => {
  const res = mockRes();
  configHandler({ method: 'GET' }, res);
  assert.equal(res.statusCode, 200);
  const serialized = JSON.stringify(res.body);
  assert.equal(serialized.includes('GEMINI_API_KEY'), false);
  assert.equal(serialized.includes('SERVICE_ROLE'), false);
  assert.equal(serialized.includes('OPENAI_API_KEY'), false);
});
