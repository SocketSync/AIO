'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const versionHandler = require('../api/version');
const configHandler = require('../api/config');
const scanReceiptHandler = require('../api/scan-receipt');
const aiChatHandler = require('../api/ai-chat');

function createMockRes() {
  return {
    statusCode: 200,
    headers: {},
    body: null,
    ended: false,
    setHeader(key, value) {
      this.headers[String(key).toLowerCase()] = value;
    },
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(payload) {
      this.body = payload;
      this.ended = true;
      return this;
    },
    end() {
      this.ended = true;
      return this;
    },
  };
}

function createReq(method, body = {}) {
  return { method, body, headers: {} };
}

test('AIO-55: CORS preflight OPTIONS returns 200 and Access-Control headers across core endpoints', async () => {
  for (const handler of [versionHandler, configHandler, scanReceiptHandler, aiChatHandler]) {
    const res = createMockRes();
    await handler(createReq('OPTIONS'), res);
    assert.equal(res.statusCode, 200);
    assert.equal(res.ended, true);
    assert.equal(res.headers['access-control-allow-origin'], '*');
    assert.ok(res.headers['access-control-allow-methods']);
  }
});

test('AIO-55: endpoints enforce strict HTTP method guards (405)', async () => {
  const versionPost = createMockRes();
  await versionHandler(createReq('POST'), versionPost);
  assert.equal(versionPost.statusCode, 405);
  assert.equal(versionPost.body.success, false);

  const configPost = createMockRes();
  await configHandler(createReq('POST'), configPost);
  assert.equal(configPost.statusCode, 405);
  assert.equal(configPost.body.success, false);

  const scanGet = createMockRes();
  await scanReceiptHandler(createReq('GET'), scanGet);
  assert.equal(scanGet.statusCode, 405);
  assert.equal(scanGet.body.success, false);

  const chatGet = createMockRes();
  await aiChatHandler(createReq('GET'), chatGet);
  assert.equal(chatGet.statusCode, 405);
  assert.equal(chatGet.body.success, false);
});

test('AIO-55: /api/config exposes only public client keys and never server secrets', async () => {
  const prevGemini = process.env.GEMINI_API_KEY;
  const prevOpenAi = process.env.OPENAI_API_KEY;
  const prevServiceRole = process.env.SUPABASE_SERVICE_ROLE_KEY;

  process.env.GEMINI_API_KEY = 'AIzaSySecretGeminiSentinelKey1234567';
  process.env.OPENAI_API_KEY = 'sk-secret-openai-sentinel-key-123456';
  process.env.SUPABASE_SERVICE_ROLE_KEY = 'eyJserviceRoleSentinelSecret';

  try {
    const res = createMockRes();
    await configHandler(createReq('GET'), res);
    assert.equal(res.statusCode, 200);
    assert.equal(res.body.success, true);

    const serialized = JSON.stringify(res.body);
    assert.ok(!serialized.includes('service_role'), 'Must not leak service_role');
    assert.ok(!serialized.includes('AIzaSySecretGeminiSentinelKey1234567'));
    assert.ok(!serialized.includes('sk-secret-openai-sentinel-key-123456'));
    assert.ok(!serialized.includes('eyJserviceRoleSentinelSecret'));
    assert.deepEqual(
      Object.keys(res.body).sort(),
      ['appUrl', 'success', 'supabaseAnonKey', 'supabaseUrl']
    );
  } finally {
    if (prevGemini === undefined) delete process.env.GEMINI_API_KEY;
    else process.env.GEMINI_API_KEY = prevGemini;
    if (prevOpenAi === undefined) delete process.env.OPENAI_API_KEY;
    else process.env.OPENAI_API_KEY = prevOpenAi;
    if (prevServiceRole === undefined) delete process.env.SUPABASE_SERVICE_ROLE_KEY;
    else process.env.SUPABASE_SERVICE_ROLE_KEY = prevServiceRole;
  }
});

test('AIO-55: /api/scan-receipt blocks invalid payload type, HTML MIME injection, and >10MB uploads', async () => {
  const nonStringRes = createMockRes();
  await scanReceiptHandler(createReq('POST', { imageBase64: { nested: true } }), nonStringRes);
  assert.equal(nonStringRes.statusCode, 400);
  assert.equal(nonStringRes.body.success, false);

  const htmlMimeRes = createMockRes();
  await scanReceiptHandler(
    createReq('POST', { imageBase64: 'data:text/html;base64,PHNjcmlwdD4=', mimeType: 'text/html' }),
    htmlMimeRes
  );
  assert.equal(htmlMimeRes.statusCode, 400);
  assert.equal(htmlMimeRes.body.success, false);

  const oversizedRes = createMockRes();
  await scanReceiptHandler(
    createReq('POST', { imageBase64: 'A'.repeat(10 * 1024 * 1024 + 1), mimeType: 'image/png' }),
    oversizedRes
  );
  assert.equal(oversizedRes.statusCode, 413);
  assert.equal(oversizedRes.body.success, false);
});

test('AIO-55: /api/ai-chat rejects empty messages with 400 EMPTY_MESSAGE', async () => {
  const res = createMockRes();
  await aiChatHandler(createReq('POST', { messages: [] }), res);
  assert.equal(res.statusCode, 400);
  assert.equal(res.body.success, false);
  assert.equal(res.body.code, 'EMPTY_MESSAGE');
});
