const test = require('node:test');
const assert = require('node:assert/strict');
const loginHandler = require('../api/login');
const aiChatHandler = require('../api/ai-chat');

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

test('AIO-251 Regression: Auth login rejects malformed email and accepts valid Demo credentials', () => {
  const badEmailRes = mockRes();
  loginHandler({ method: 'POST', body: { email: 'invalid-email', passwordHash: 'abc' } }, badEmailRes);
  assert.equal(badEmailRes.statusCode, 400);
  assert.equal(badEmailRes.body.code, 'INVALID_EMAIL');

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
  assert.equal(okRes.body.account.email, 'demo@finwise-app.xyz');
});

test('AIO-251 Regression: AI Chat validates request method, messages array, and handles unconfigured keys cleanly', async () => {
  const getRes = mockRes();
  await aiChatHandler({ method: 'GET', body: {} }, getRes);
  assert.equal(getRes.statusCode, 405);

  const emptyRes = mockRes();
  await aiChatHandler({ method: 'POST', body: { messages: [] } }, emptyRes);
  assert.equal(emptyRes.statusCode, 400);

  const prevGem = process.env.GEMINI_API_KEY;
  const prevOai = process.env.OPENAI_API_KEY;
  delete process.env.GEMINI_API_KEY;
  delete process.env.OPENAI_API_KEY;
  try {
    const noKeyRes = mockRes();
    await aiChatHandler({
      method: 'POST',
      body: {
        messages: [{ role: 'user', text: 'Can I afford RM 50 dinner?' }],
        financialContext: { currency: 'RM', availableBalance: 5000, monthlyBudget: 2500, spentThisMonth: 400, remainingBudget: 2100 }
      }
    }, noKeyRes);
    assert.equal(noKeyRes.statusCode, 503);
    assert.equal(noKeyRes.body.code, 'AI_NOT_CONFIGURED');
  } finally {
    if (prevGem !== undefined) process.env.GEMINI_API_KEY = prevGem;
    if (prevOai !== undefined) process.env.OPENAI_API_KEY = prevOai;
  }
});
