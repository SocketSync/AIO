const test = require('node:test');
const assert = require('node:assert/strict');
const handler = require('../api/scan-receipt');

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

test('AIO-214: scan-receipt handles slow/aborted Gemini calls and fails over to OpenAI cleanly', async () => {
  const origFetch = global.fetch;
  const prevGemini = process.env.GEMINI_API_KEY;
  const prevOpenAi = process.env.OPENAI_API_KEY;
  handler._clearCache();

  process.env.GEMINI_API_KEY = 'AIzaSyTestSlowNetworkKey1234567890';
  process.env.OPENAI_API_KEY = 'sk-test-slow-network-openai-key-1234';

  global.fetch = async (url, init) => {
    if (String(url).includes('generativelanguage.googleapis.com')) {
      const err = new Error('The operation was aborted due to timeout');
      err.name = 'AbortError';
      throw err;
    }
    return {
      ok: true,
      status: 200,
      async json() {
        return {
          choices: [{
            message: {
              content: JSON.stringify({
                merchant: 'Slow Net Mart',
                amount: 18.40,
                category: 'Groceries',
                date: '2026-06-15',
                receipt_items: [{ item_name: 'Bread', price: 18.40, quantity: 1, category: 'Groceries' }]
              })
            }
          }]
        };
      }
    };
  };

  try {
    const res = createMockRes();
    await handler({
      method: 'POST',
      body: {
        imageBase64: Buffer.from('slow-receipt-image').toString('base64'),
        mimeType: 'image/jpeg'
      }
    }, res);

    assert.equal(res.statusCode, 200);
    assert.equal(res.body.success, true);
    assert.equal(res.body.engine, 'openai (gpt-4o-mini)');
    assert.equal(res.body.merchant, 'Slow Net Mart');
  } finally {
    global.fetch = origFetch;
    if (prevGemini === undefined) delete process.env.GEMINI_API_KEY;
    else process.env.GEMINI_API_KEY = prevGemini;
    if (prevOpenAi === undefined) delete process.env.OPENAI_API_KEY;
    else process.env.OPENAI_API_KEY = prevOpenAi;
    handler._clearCache();
  }
});

test('AIO-214: scan-receipt returns structured allModelsFailed payload when all vision providers time out', async () => {
  const origFetch = global.fetch;
  const prevGemini = process.env.GEMINI_API_KEY;
  const prevOpenAi = process.env.OPENAI_API_KEY;
  handler._clearCache();

  process.env.GEMINI_API_KEY = 'AIzaSyTestSlowNetworkKey1234567890';
  delete process.env.OPENAI_API_KEY;

  global.fetch = async () => {
    const err = new Error('The operation was aborted due to timeout');
    err.name = 'AbortError';
    throw err;
  };

  try {
    const res = createMockRes();
    await handler({
      method: 'POST',
      body: {
        imageBase64: Buffer.from('all-timeout-receipt').toString('base64'),
        mimeType: 'image/jpeg'
      }
    }, res);

    assert.equal(res.statusCode, 200);
    assert.equal(res.body.success, false);
    assert.equal(res.body.allModelsFailed, true);
    assert.match(res.body.message, /unavailable/i);
  } finally {
    global.fetch = origFetch;
    if (prevGemini === undefined) delete process.env.GEMINI_API_KEY;
    else process.env.GEMINI_API_KEY = prevGemini;
    if (prevOpenAi !== undefined) process.env.OPENAI_API_KEY = prevOpenAi;
    handler._clearCache();
  }
});
