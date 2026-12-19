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

test('AIO-168: scan-receipt response includes field-level confidence metadata', async () => {
  const prevGemini = process.env.GEMINI_API_KEY;
  const prevOpenAi = process.env.OPENAI_API_KEY;
  delete process.env.GEMINI_API_KEY;
  delete process.env.OPENAI_API_KEY;

  try {
    const res = createMockRes();
    await handler({
      method: 'POST',
      body: { filename: 'aeon-receipt.jpg' }
    }, res);

    assert.equal(res.statusCode, 200);
    assert.equal(res.body.success, true);
    assert.ok(res.body.confidence, 'confidence metadata should be present');
    assert.equal(typeof res.body.confidence.score, 'number');
    assert.ok(['high', 'medium', 'low'].includes(res.body.confidence.level));
    assert.ok(res.body.confidence.fields);
    assert.equal(typeof res.body.confidence.fields.merchant, 'number');
    assert.equal(typeof res.body.confidence.fields.amount, 'number');
  } finally {
    if (prevGemini !== undefined) process.env.GEMINI_API_KEY = prevGemini;
    if (prevOpenAi !== undefined) process.env.OPENAI_API_KEY = prevOpenAi;
  }
});
