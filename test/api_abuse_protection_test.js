'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const {
  extractClientIp,
  enforcePayloadSizeLimit,
  createSlidingWindowLimiter,
} = require('../api/lib/abuse-guard');

test('AIO-249: extractClientIp parses x-forwarded-for, x-real-ip, and socket fallback', () => {
  assert.equal(
    extractClientIp({ headers: { 'x-forwarded-for': '203.0.113.10, 10.0.0.1' } }),
    '203.0.113.10'
  );
  assert.equal(extractClientIp({ headers: { 'x-real-ip': '198.51.100.7' } }), '198.51.100.7');
  assert.equal(extractClientIp({ headers: {}, socket: { remoteAddress: '127.0.0.1' } }), '127.0.0.1');
  assert.equal(extractClientIp({ headers: {} }), 'unknown');
});

test('AIO-249: enforcePayloadSizeLimit allows valid bodies and rejects oversized bodies with 413', () => {
  const ok = enforcePayloadSizeLimit({ message: 'hi' }, 1024);
  assert.equal(ok.allowed, true);
  assert.ok(ok.byteLength > 0);

  const blocked = enforcePayloadSizeLimit({ data: 'x'.repeat(200) }, 64);
  assert.equal(blocked.allowed, false);
  assert.equal(blocked.status, 413);
  assert.match(blocked.message, /Payload too large/);
});

test('AIO-249: createSlidingWindowLimiter throttles bursts (429) and resets after window expires', () => {
  let clock = 1_000;
  const limiter = createSlidingWindowLimiter({
    maxRequests: 3,
    windowMs: 10_000,
    maxClients: 2,
    now: () => clock,
  });

  assert.equal(limiter.check('ip-a').allowed, true);
  clock += 1_000;
  assert.equal(limiter.check('ip-a').remaining, 1);
  clock += 1_000;
  assert.equal(limiter.check('ip-a').remaining, 0);

  const blocked = limiter.check('ip-a');
  assert.equal(blocked.allowed, false);
  assert.equal(blocked.status, 429);
  assert.ok(blocked.retryAfterSeconds >= 1);

  // Separate client stays unaffected and evicts oldest client when maxClients=2 is exceeded
  assert.equal(limiter.check('ip-b').allowed, true);
  assert.equal(limiter.check('ip-c').allowed, true);
  assert.equal(limiter.size(), 2);

  // Advance past window -> requests are permitted again
  clock += 11_000;
  const recovered = limiter.check('ip-a');
  assert.equal(recovered.allowed, true);
  assert.equal(recovered.remaining, 2);
});
