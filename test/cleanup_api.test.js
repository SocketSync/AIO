const test = require('node:test');
const assert = require('node:assert/strict');
const handler = require('../api/cleanup.js');

function createMockRes() {
  const res = {
    headers: {},
    statusCode: 200,
    body: null,
    ended: false,
    setHeader(k, v) { this.headers[k] = v; },
    status(c) { this.statusCode = c; return this; },
    json(b) { this.body = b; return this; },
    end() { this.ended = true; return this; }
  };
  return res;
}

const origEnv = { ...process.env };
const origFetch = global.fetch;

test.afterEach(() => {
  process.env = { ...origEnv };
  global.fetch = origFetch;
});

test('AIO-140: rejects unsupported HTTP methods with 405', async () => {
  const res = createMockRes();
  await handler({ method: 'DELETE', headers: {} }, res);
  assert.equal(res.statusCode, 405);
  assert.equal(res.body.success, false);
});

test('AIO-140: returns 503 when cleanup env vars are missing', async () => {
  delete process.env.CRON_SECRET;
  delete process.env.SUPABASE_URL;
  delete process.env.SUPABASE_SERVICE_ROLE_KEY;
  const res = createMockRes();
  await handler({ method: 'GET', headers: {} }, res);
  assert.equal(res.statusCode, 503);
});

test('AIO-140: rejects missing or invalid bearer secret with 401', async () => {
  process.env.CRON_SECRET = 'super-secret-token';
  process.env.SUPABASE_URL = 'https://example.supabase.co';
  process.env.SUPABASE_SERVICE_ROLE_KEY = 'service-role-secret';

  const res = createMockRes();
  await handler({ method: 'GET', headers: { authorization: 'Bearer wrong-token' } }, res);
  assert.equal(res.statusCode, 401);
});

test('AIO-140: executes Supabase purge RPC with valid CRON_SECRET', async () => {
  process.env.CRON_SECRET = 'super-secret-token';
  process.env.SUPABASE_URL = 'https://example.supabase.co';
  process.env.SUPABASE_SERVICE_ROLE_KEY = 'service-role-secret';

  let calledUrl = null;
  let calledBody = null;
  global.fetch = async (url, opts) => {
    calledUrl = url;
    calledBody = JSON.parse(opts.body);
    return {
      ok: true,
      json: async () => ({ transactions_purged: 3, savings_goals_purged: 1, total_purged: 4 })
    };
  };

  const res = createMockRes();
  await handler({
    method: 'POST',
    headers: { authorization: 'Bearer super-secret-token' },
    body: { retentionDays: 45 }
  }, res);

  assert.equal(res.statusCode, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.retentionDays, 45);
  assert.equal(res.body.result.total_purged, 4);
  assert.equal(calledUrl, 'https://example.supabase.co/rest/v1/rpc/purge_soft_deleted_records');
  assert.equal(calledBody.retention_days, 45);
});

test('AIO-140: returns sanitized 502 error when Supabase RPC fails', async () => {
  process.env.CRON_SECRET = 'super-secret-token';
  process.env.SUPABASE_URL = 'https://example.supabase.co';
  process.env.SUPABASE_SERVICE_ROLE_KEY = 'service-role-secret';

  global.fetch = async () => ({ ok: false, status: 500 });

  const res = createMockRes();
  await handler({
    method: 'GET',
    headers: { authorization: 'Bearer super-secret-token' }
  }, res);

  assert.equal(res.statusCode, 502);
  assert.equal(res.body.success, false);
});
