const test = require('node:test');
const assert = require('node:assert/strict');
const handler = require('../api/scan-receipt');

function createMockRes() {
  return {
    statusCode: 200,
    headers: {},
    body: null,
    ended: false,
    setHeader(k, v) {
      this.headers[k.toLowerCase()] = v;
    },
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(obj) {
      this.body = obj;
      this.ended = true;
      return this;
    },
    end() {
      this.ended = true;
      return this;
    }
  };
}

function createReq(method, body = {}) {
  return { method, body };
}

test('AIO-115: OPTIONS returns 200 and GET returns 405', async () => {
  const optRes = createMockRes();
  await handler(createReq('OPTIONS'), optRes);
  assert.equal(optRes.statusCode, 200);
  assert.equal(optRes.ended, true);

  const getRes = createMockRes();
  await handler(createReq('GET'), getRes);
  assert.equal(getRes.statusCode, 405);
  assert.equal(getRes.body.success, false);
});

test('AIO-115: rejects non-string imageBase64 (400), disallowed MIME (400), and >10MB payload (413)', async () => {
  const badTypeRes = createMockRes();
  await handler(createReq('POST', { imageBase64: 12345 }), badTypeRes);
  assert.equal(badTypeRes.statusCode, 400);

  const badMimeRes = createMockRes();
  await handler(
    createReq('POST', { imageBase64: 'data:text/html;base64,PGI+', mimeType: 'text/html' }),
    badMimeRes
  );
  assert.equal(badMimeRes.statusCode, 400);

  const hugeRes = createMockRes();
  await handler(
    createReq('POST', { imageBase64: 'A'.repeat(10 * 1024 * 1024 + 10), mimeType: 'image/jpeg' }),
    hugeRes
  );
  assert.equal(hugeRes.statusCode, 413);
});

test('AIO-115: Gemini vision sends x-goog-api-key header, parses currency & validates calendar date, and caches', async () => {
  handler._clearCache();
  const prevGemini = process.env.GEMINI_API_KEY;
  const prevOpenAi = process.env.OPENAI_API_KEY;
  const originalFetch = global.fetch;

  process.env.GEMINI_API_KEY = 'AIzaSyTestKeyValue1234567890abcdef';
  process.env.OPENAI_API_KEY = '';

  let fetchCalls = 0;
  let seenUrl = '';
  let seenHeaders = {};
  global.fetch = async (url, opts) => {
    fetchCalls += 1;
    seenUrl = String(url);
    seenHeaders = opts.headers || {};
    return {
      ok: true,
      status: 200,
      async json() {
        return {
          candidates: [
            {
              content: {
                parts: [
                  {
                    text: JSON.stringify({
                      merchant: '<script>Jaya Grocer</script>',
                      amount: 'RM 1,234.50',
                      category: 'Groceries',
                      date: '2026-99-99',
                      receipt_items: [{ item_name: 'Organic Oats', price: 14.5, quantity: 1 }]
                    })
                  }
                ]
              }
            }
          ]
        };
      }
    };
  };

  try {
    const reqBody = {
      imageBase64: 'data:image/jpeg;base64,dGVzdGltYWdlMQ==',
      mimeType: 'image/jpeg'
    };

    const res1 = createMockRes();
    await handler(createReq('POST', reqBody), res1);
    assert.equal(res1.statusCode, 200);
    assert.equal(res1.body.success, true);
    assert.equal(res1.body.amount, 1234.5);
    assert.equal(res1.body.merchant, 'scriptJaya Grocer/script');
    assert.match(res1.body.date, /^\d{4}-\d{2}-\d{2}$/);
    assert.notEqual(res1.body.date, '2026-99-99');
    assert.equal(seenUrl.includes('key='), false);
    assert.equal(seenHeaders['x-goog-api-key'], process.env.GEMINI_API_KEY);

    // Repeat identical image -> served from cache without extra fetch
    const res2 = createMockRes();
    await handler(createReq('POST', reqBody), res2);
    assert.equal(res2.statusCode, 200);
    assert.equal(res2.body.cached, true);
    assert.equal(fetchCalls, 1);
  } finally {
    global.fetch = originalFetch;
    process.env.GEMINI_API_KEY = prevGemini;
    process.env.OPENAI_API_KEY = prevOpenAi;
    handler._clearCache();
  }
});

test('AIO-115: Gemini 429 continues fallback chain to second model', async () => {
  handler._clearCache();
  const prevGemini = process.env.GEMINI_API_KEY;
  const originalFetch = global.fetch;
  process.env.GEMINI_API_KEY = 'AIzaSyTestKeyValue1234567890abcdef';

  const urlsCalled = [];
  global.fetch = async (url) => {
    urlsCalled.push(String(url));
    if (urlsCalled.length === 1) {
      return { ok: false, status: 429, async text() { return 'rate limited'; } };
    }
    return {
      ok: true,
      status: 200,
      async json() {
        return {
          candidates: [
            {
              content: {
                parts: [
                  {
                    text: JSON.stringify({
                      merchant: 'Village Grocer',
                      amount: 55.2,
                      category: 'Groceries',
                      date: '2026-12-09'
                    })
                  }
                ]
              }
            }
          ]
        };
      }
    };
  };

  try {
    const res = createMockRes();
    await handler(createReq('POST', { imageBase64: 'data:image/png;base64,ZmFsbGJhY2s=', mimeType: 'image/png' }), res);
    assert.equal(urlsCalled.length, 2);
    assert.equal(res.body.success, true);
    assert.equal(res.body.merchant, 'Village Grocer');
  } finally {
    global.fetch = originalFetch;
    process.env.GEMINI_API_KEY = prevGemini;
    handler._clearCache();
  }
});

test('AIO-115: Gemini 400 API_KEY_INVALID flags invalidApiKey and malformed 200 never returns fake demo preset', async () => {
  handler._clearCache();
  const prevGemini = process.env.GEMINI_API_KEY;
  const prevOpenAi = process.env.OPENAI_API_KEY;
  const originalFetch = global.fetch;

  process.env.GEMINI_API_KEY = 'AIzaSyTestKeyValue1234567890abcdef';
  process.env.OPENAI_API_KEY = '';

  global.fetch = async () => ({
    ok: false,
    status: 400,
    async text() {
      return 'API_KEY_INVALID';
    }
  });

  try {
    const invalidRes = createMockRes();
    await handler(createReq('POST', { imageBase64: 'data:image/jpeg;base64,aW52YWxpZA==', mimeType: 'image/jpeg' }), invalidRes);
    assert.equal(invalidRes.body.success, false);
    assert.equal(invalidRes.body.invalidApiKey, true);

    // Malformed non-JSON 200 responses must return allModelsFailed, not demo preset
    global.fetch = async () => ({
      ok: true,
      status: 200,
      async json() {
        return { candidates: [{ content: { parts: [{ text: 'not json at all' }] } }] };
      }
    });

    const malformedRes = createMockRes();
    await handler(createReq('POST', { imageBase64: 'data:image/jpeg;base64,bWFsZm9ybWVk', mimeType: 'image/jpeg' }), malformedRes);
    assert.equal(malformedRes.body.success, false);
    assert.equal(malformedRes.body.allModelsFailed, true);
  } finally {
    global.fetch = originalFetch;
    process.env.GEMINI_API_KEY = prevGemini;
    process.env.OPENAI_API_KEY = prevOpenAi;
    handler._clearCache();
  }
});

test('AIO-115: Gemini failure fails over to OpenAI Vision and demo mode works without image/keys', async () => {
  handler._clearCache();
  const prevGemini = process.env.GEMINI_API_KEY;
  const prevOpenAi = process.env.OPENAI_API_KEY;
  const originalFetch = global.fetch;

  process.env.GEMINI_API_KEY = '';
  process.env.OPENAI_API_KEY = 'sk-test-openai-key-1234567890abcdef';

  global.fetch = async (url) => {
    assert.ok(String(url).includes('api.openai.com'));
    return {
      ok: true,
      status: 200,
      async json() {
        return {
          choices: [
            {
              message: {
                content: JSON.stringify({
                  merchant: 'Starbucks Malaysia',
                  amount: 18.9,
                  category: 'Food & Dining',
                  date: '2026-12-09'
                })
              }
            }
          ]
        };
      }
    };
  };

  try {
    const openAiRes = createMockRes();
    await handler(createReq('POST', { imageBase64: 'data:image/jpeg;base64,b3BlbmFp', mimeType: 'image/jpeg' }), openAiRes);
    assert.equal(openAiRes.body.success, true);
    assert.equal(openAiRes.body.engine, 'openai (gpt-4o-mini)');

    process.env.OPENAI_API_KEY = '';
    const demoRes = createMockRes();
    await handler(createReq('POST', { filename: 'starbucks.jpg' }), demoRes);
    assert.equal(demoRes.statusCode, 200);
    assert.equal(demoRes.body.success, true);
    assert.equal(demoRes.body.merchant, 'Starbucks Coffee');
  } finally {
    global.fetch = originalFetch;
    process.env.GEMINI_API_KEY = prevGemini;
    process.env.OPENAI_API_KEY = prevOpenAi;
    handler._clearCache();
  }
});

test('scan-receipt falls back past 404 models and skips thought parts', async () => {
  handler._clearCache();
  const prevGemini = process.env.GEMINI_API_KEY;
  const prevOpenAi = process.env.OPENAI_API_KEY;
  const originalFetch = global.fetch;

  process.env.GEMINI_API_KEY = 'AIzaSyTestKeyValue1234567890abcdef';
  process.env.OPENAI_API_KEY = '';

  const calledUrls = [];
  global.fetch = async (url) => {
    const u = String(url);
    calledUrls.push(u);
    if (calledUrls.length === 1) {
      return { ok: false, status: 404, async text() { return 'Model not found'; } };
    }
    return {
      ok: true,
      status: 200,
      async json() {
        return {
          candidates: [
            {
              content: {
                parts: [
                  { thought: true, text: 'reasoning about receipt...' },
                  {
                    text: JSON.stringify({
                      merchant: 'Jaya Grocer',
                      amount: 42.3,
                      category: 'Groceries',
                      date: '2026-12-24'
                    })
                  }
                ]
              }
            }
          ]
        };
      }
    };
  };

  try {
    const res = createMockRes();
    await handler(
      createReq('POST', { imageBase64: 'data:image/png;base64,Zm91cm9mb3Vy', mimeType: 'image/png' }),
      res
    );
    assert.equal(calledUrls.length, 2);
    assert.equal(res.statusCode, 200);
    assert.equal(res.body.success, true);
    assert.equal(res.body.merchant, 'Jaya Grocer');
    assert.equal(res.body.amount, 42.3);
  } finally {
    global.fetch = originalFetch;
    process.env.GEMINI_API_KEY = prevGemini;
    process.env.OPENAI_API_KEY = prevOpenAi;
    handler._clearCache();
  }
});

test('scan-receipt discovers an active flash model when all static models return 404', async () => {
  handler._clearCache();
  const prevGemini = process.env.GEMINI_API_KEY;
  const prevOpenAi = process.env.OPENAI_API_KEY;
  const originalFetch = global.fetch;

  process.env.GEMINI_API_KEY = 'AIzaSyTestKeyValue1234567890abcdef';
  process.env.OPENAI_API_KEY = '';

  let listCalled = false;
  let discoveredCalled = false;
  global.fetch = async (url, opts) => {
    const u = String(url);
    if (opts && opts.method === 'GET' && u.endsWith('/v1beta/models')) {
      listCalled = true;
      return {
        ok: true,
        status: 200,
        async json() {
          return {
            models: [
              { name: 'models/gemini-3.8-flash-tts', supportedGenerationMethods: ['generateContent'] },
              { name: 'models/gemini-9-flash-lite', supportedGenerationMethods: ['generateContent'] }
            ]
          };
        }
      };
    }
    if (u.includes('gemini-9-flash-lite')) {
      discoveredCalled = true;
      return {
        ok: true,
        status: 200,
        async json() {
          return {
            candidates: [
              {
                content: {
                  parts: [
                    {
                      text: JSON.stringify({
                        merchant: 'Tealive',
                        amount: 12.9,
                        category: 'Food & Dining',
                        date: '2026-12-24'
                      })
                    }
                  ]
                }
              }
            ]
          };
        }
      };
    }
    return { ok: false, status: 404, async text() { return 'Model retired'; } };
  };

  try {
    const res = createMockRes();
    await handler(
      createReq('POST', { imageBase64: 'data:image/png;base64,ZGlzY292ZXI=', mimeType: 'image/png' }),
      res
    );
    assert.equal(listCalled, true);
    assert.equal(discoveredCalled, true);
    assert.equal(res.statusCode, 200);
    assert.equal(res.body.success, true);
    assert.equal(res.body.engine, 'gemini (gemini-9-flash-lite)');
    assert.equal(res.body.merchant, 'Tealive');
  } finally {
    global.fetch = originalFetch;
    process.env.GEMINI_API_KEY = prevGemini;
    process.env.OPENAI_API_KEY = prevOpenAi;
    handler._clearCache();
  }
});
