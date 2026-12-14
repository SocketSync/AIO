const assert = require('node:assert/strict');
const { test } = require('node:test');
const purchaseInsightsEndpoint = require('../api/ai-purchase-insights');

function createResponse() {
  return {
    headers: {},
    statusCode: null,
    body: null,
    setHeader(name, value) {
      this.headers[name] = value;
    },
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(body) {
      this.body = body;
      return this;
    },
    end() {
      return this;
    }
  };
}

function recentTransactions() {
  const now = new Date();
  return [
    { merchant: 'Cafe Example', category: 'Food & Dining', amount: 12.5, date: now.toISOString() },
    { merchant: 'Cafe Example', category: 'Food & Dining', amount: 8, date: new Date(now - 86400000).toISOString() },
    { merchant: 'Book Shop', category: 'Shopping', amount: 20, date: new Date(now - 2 * 86400000).toISOString() }
  ];
}

test('generates AI purchase insights from compact transaction summaries', async t => {
  const previousKey = process.env.GEMINI_API_KEY;
  const previousOpenAiKey = process.env.OPENAI_API_KEY;
  const previousFetch = global.fetch;
  let promptText = '';

  t.after(() => {
    if (previousKey === undefined) delete process.env.GEMINI_API_KEY;
    else process.env.GEMINI_API_KEY = previousKey;
    if (previousOpenAiKey === undefined) delete process.env.OPENAI_API_KEY;
    else process.env.OPENAI_API_KEY = previousOpenAiKey;
    global.fetch = previousFetch;
  });

  process.env.GEMINI_API_KEY = 'test-gemini-api-key-with-more-than-20-chars';
  delete process.env.OPENAI_API_KEY;
  global.fetch = async (_url, options) => {
    const request = JSON.parse(options.body);
    promptText = request.contents[0].parts[0].text;
    return {
      ok: true,
      status: 200,
      json: async () => ({
        candidates: [
          { content: { parts: [{ text: 'Consider planning your cafe visits.' }] } }
        ]
      })
    };
  };

  const response = createResponse();
  await purchaseInsightsEndpoint(
    { method: 'POST', body: { recentTransactions: recentTransactions() } },
    response
  );

  assert.equal(response.statusCode, 200);
  assert.equal(response.body.engine, 'gemini-insights');
  assert.match(response.body.insight, /planning your cafe visits/);
  assert.match(promptText, /Cafe Example/);
  assert.match(promptText, /Food & Dining/);
});

test('skips paid AI generation when there are fewer than three non-itemized transactions', async t => {
  const previousKey = process.env.GEMINI_API_KEY;
  const previousOpenAiKey = process.env.OPENAI_API_KEY;
  const previousFetch = global.fetch;
  let fetchCalled = false;

  t.after(() => {
    if (previousKey === undefined) delete process.env.GEMINI_API_KEY;
    else process.env.GEMINI_API_KEY = previousKey;
    if (previousOpenAiKey === undefined) delete process.env.OPENAI_API_KEY;
    else process.env.OPENAI_API_KEY = previousOpenAiKey;
    global.fetch = previousFetch;
  });

  process.env.GEMINI_API_KEY = 'test-gemini-api-key-with-more-than-20-chars';
  delete process.env.OPENAI_API_KEY;
  global.fetch = async () => {
    fetchCalled = true;
    throw new Error('AI should not be called');
  };

  const response = createResponse();
  await purchaseInsightsEndpoint(
    { method: 'POST', body: { recentTransactions: recentTransactions().slice(0, 2) } },
    response
  );

  assert.equal(fetchCalled, false);
  assert.equal(response.statusCode, 200);
  assert.equal(response.body.engine, 'smart-pattern-agent');
});
