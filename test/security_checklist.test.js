const test = require('node:test');
const assert = require('node:assert/strict');
const investingHandler = require('../api/investing-eod');
const loginHandler = require('../api/login');
const configHandler = require('../api/config');
const scanReceiptHandler = require('../api/scan-receipt');
const {
  enforceMethod,
  enforceRateLimit,
  verifySupabaseBearer,
  enforceVerifiedRateLimit,
  _clearAuthCache,
} = require('../api/_validation');
const { createSlidingWindowLimiter } = require('../api/lib/abuse-guard');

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

test('Beta 1.0.2: investing-eod cron fails closed when CRON_SECRET is missing', async () => {
  const prev = process.env.CRON_SECRET;
  delete process.env.CRON_SECRET;
  try {
    const res = mockRes();
    await investingHandler({ method: 'GET', query: { cron: '1' }, headers: {} }, res);
    assert.equal(res.statusCode, 503);
    assert.equal(res.body.code, 'CRON_SECRET_MISSING');
  } finally {
    if (prev !== undefined) process.env.CRON_SECRET = prev;
  }
});

test('Beta 1.0.2: enforceMethod enforces CORS allowlist for browser origins and keeps * for native clients', () => {
  const resProd = mockRes();
  assert.equal(enforceMethod({ method: 'GET', headers: { origin: 'https://www.finwise-app.xyz' } }, resProd, ['GET']), true);
  assert.equal(resProd.headers['Access-Control-Allow-Origin'], 'https://www.finwise-app.xyz');
  assert.equal(resProd.headers.Vary, 'Origin');

  const resPreview = mockRes();
  enforceMethod({ method: 'GET', headers: { origin: 'https://aio-preview.vercel.app' } }, resPreview, ['GET']);
  assert.equal(resPreview.headers['Access-Control-Allow-Origin'], 'https://aio-preview.vercel.app');

  const resEvil = mockRes();
  enforceMethod({ method: 'GET', headers: { origin: 'https://evil.example' } }, resEvil, ['GET']);
  assert.equal(resEvil.headers['Access-Control-Allow-Origin'], 'https://www.finwise-app.xyz');

  const resNative = mockRes();
  enforceMethod({ method: 'GET', headers: {} }, resNative, ['GET']);
  assert.equal(resNative.headers['Access-Control-Allow-Origin'], '*');
});

test('Beta 1.0.2: scan-receipt ignores client-supplied apiKey override when server key is missing', async () => {
  const prevGemini = process.env.GEMINI_API_KEY;
  const prevOpenAi = process.env.OPENAI_API_KEY;
  const origFetch = global.fetch;
  let fetchCalled = false;
  delete process.env.GEMINI_API_KEY;
  delete process.env.OPENAI_API_KEY;
  global.fetch = async () => {
    fetchCalled = true;
    throw new Error('Should not call Gemini with client apiKey');
  };
  scanReceiptHandler._clearCache();
  try {
    const res = mockRes();
    await scanReceiptHandler({
      method: 'POST',
      headers: {},
      body: {
        imageBase64: 'data:image/jpeg;base64,aGVsbG8=',
        mimeType: 'image/jpeg',
        apiKey: 'AIzaSyClientInjectedKey1234567890abcdef',
      },
    }, res);
    assert.equal(fetchCalled, false);
    assert.equal(res.statusCode, 200);
    assert.equal(res.body.needsApiKey, true);
  } finally {
    global.fetch = origFetch;
    scanReceiptHandler._clearCache();
    if (prevGemini !== undefined) process.env.GEMINI_API_KEY = prevGemini;
    if (prevOpenAi !== undefined) process.env.OPENAI_API_KEY = prevOpenAi;
  }
});

test('Beta 1.0.2: enforceRateLimit returns 429 RATE_LIMITED when anonymous quota is exceeded', () => {
  const anon = createSlidingWindowLimiter({ maxRequests: 2, windowMs: 60000 });
  const auth = createSlidingWindowLimiter({ maxRequests: 5, windowMs: 60000 });
  const req = { headers: { 'x-forwarded-for': '198.51.100.42' } };

  assert.equal(enforceRateLimit(req, mockRes(), { authLimiter: auth, anonLimiter: anon, endpointName: 'test' }), true);
  assert.equal(enforceRateLimit(req, mockRes(), { authLimiter: auth, anonLimiter: anon, endpointName: 'test' }), true);
  const blockedRes = mockRes();
  assert.equal(enforceRateLimit(req, blockedRes, { authLimiter: auth, anonLimiter: anon, endpointName: 'test' }), false);
  assert.equal(blockedRes.statusCode, 429);
  assert.equal(blockedRes.body.code, 'RATE_LIMITED');
});

test('Beta 1.0.3: forged 3-part Bearer JWT fails verification and cannot bypass anon rate limiter', async () => {
  _clearAuthCache();
  const origFetch = global.fetch;
  global.fetch = async () => ({ ok: false, status: 401, async json() { return { message: 'invalid' }; } });

  try {
    const forgedReq = {
      headers: {
        authorization: 'Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJmYWtlIn0.invalid_signature',
        'x-forwarded-for': '203.0.113.77',
      },
    };
    const verified = await verifySupabaseBearer(forgedReq);
    assert.equal(verified.verified, false);
    assert.equal(verified.userId, null);

    const anon = createSlidingWindowLimiter({ maxRequests: 1, windowMs: 60000 });
    const auth = createSlidingWindowLimiter({ maxRequests: 10, windowMs: 60000 });
    assert.equal(await enforceVerifiedRateLimit(forgedReq, mockRes(), { authLimiter: auth, anonLimiter: anon, endpointName: 't' }), true);
    const blocked = mockRes();
    assert.equal(await enforceVerifiedRateLimit(forgedReq, blocked, { authLimiter: auth, anonLimiter: anon, endpointName: 't' }), false);
    assert.equal(blocked.statusCode, 429);
  } finally {
    global.fetch = origFetch;
    _clearAuthCache();
  }
});

test('Beta 1.0.3: valid verified Bearer JWT is cached and receives authenticated rate-limit tier', async () => {
  _clearAuthCache();
  const origFetch = global.fetch;
  let fetchCalls = 0;
  global.fetch = async () => {
    fetchCalls += 1;
    return { ok: true, status: 200, async json() { return { id: 'user-verified-1' }; } };
  };

  try {
    const validReq = {
      headers: {
        authorization: 'Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ1c2VyLTEifQ.valid_sig',
        'x-forwarded-for': '203.0.113.88',
      },
    };
    const anon = createSlidingWindowLimiter({ maxRequests: 1, windowMs: 60000 });
    const auth = createSlidingWindowLimiter({ maxRequests: 3, windowMs: 60000 });

    assert.equal(await enforceVerifiedRateLimit(validReq, mockRes(), { authLimiter: auth, anonLimiter: anon, endpointName: 't2' }), true);
    assert.equal(await enforceVerifiedRateLimit(validReq, mockRes(), { authLimiter: auth, anonLimiter: anon, endpointName: 't2' }), true);
    assert.equal(await enforceVerifiedRateLimit(validReq, mockRes(), { authLimiter: auth, anonLimiter: anon, endpointName: 't2' }), true);
    assert.equal(fetchCalls, 1, 'Second and third calls must reuse cached JWT verification');

    const blocked = mockRes();
    assert.equal(await enforceVerifiedRateLimit(validReq, blocked, { authLimiter: auth, anonLimiter: anon, endpointName: 't2' }), false);
    assert.equal(blocked.statusCode, 429);
  } finally {
    global.fetch = origFetch;
    _clearAuthCache();
  }
});
