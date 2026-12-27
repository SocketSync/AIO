'use strict';

const versionHandler = require('../api/version');
const configHandler = require('../api/config');
const scanReceiptHandler = require('../api/scan-receipt');
const purchaseInsightsHandler = require('../api/ai-purchase-insights');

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

/**
 * Evaluates an HTTP handler response against an expected contract predicate.
 *
 * @param {string} name Human-readable check name
 * @param {Function} handler Serverless handler `(req, res) => Promise<void>|void`
 * @param {Object} req Mock request `{ method, body, headers }`
 * @param {(res: Object) => boolean} validator Contract assertion predicate
 * @returns {Promise<{ name: string, passed: boolean, statusCode: number, detail: string }>}
 */
async function verifyEndpointContract(name, handler, req, validator) {
  const res = createMockRes();
  try {
    await handler(req, res);
    const passed = Boolean(validator(res));
    return {
      name,
      passed,
      statusCode: res.statusCode,
      detail: passed ? 'OK' : `Unexpected response: status=${res.statusCode} body=${JSON.stringify(res.body)}`,
    };
  } catch (err) {
    return {
      name,
      passed: false,
      statusCode: res.statusCode,
      detail: err && err.message ? err.message : String(err),
    };
  }
}

/**
 * Runs the full post-deployment serverless contract smoke suite (AIO-262).
 *
 * @returns {Promise<{ passed: number, failed: number, allPassed: boolean, checks: Array<Object> }>}
 */
async function runHandlerSmokeSuite() {
  const checks = [];

  checks.push(
    await verifyEndpointContract(
      'GET /api/version returns success metadata',
      versionHandler,
      { method: 'GET', body: {}, headers: {} },
      (res) => res.statusCode === 200 && res.body?.success === true && typeof res.body.version === 'number'
    )
  );

  checks.push(
    await verifyEndpointContract(
      'GET /api/config returns public Supabase config only',
      configHandler,
      { method: 'GET', body: {}, headers: {} },
      (res) =>
        res.statusCode === 200 &&
        res.body?.success === true &&
        typeof res.body.supabaseUrl === 'string' &&
        typeof res.body.supabaseAnonKey === 'string' &&
        !JSON.stringify(res.body).includes('service_role')
    )
  );

  checks.push(
    await verifyEndpointContract(
      'OPTIONS /api/scan-receipt returns CORS 200',
      scanReceiptHandler,
      { method: 'OPTIONS', body: {}, headers: {} },
      (res) => res.statusCode === 200 && res.headers['access-control-allow-origin'] === '*'
    )
  );

  checks.push(
    await verifyEndpointContract(
      'GET /api/scan-receipt returns 405 Method Not Allowed',
      scanReceiptHandler,
      { method: 'GET', body: {}, headers: {} },
      (res) => res.statusCode === 405 && res.body?.success === false
    )
  );

  checks.push(
    await verifyEndpointContract(
      'POST /api/scan-receipt demo mode parses sample receipt cleanly',
      scanReceiptHandler,
      { method: 'POST', body: { filename: 'starbucks_smoke.jpg' }, headers: {} },
      (res) =>
        res.statusCode === 200 &&
        res.body?.success === true &&
        typeof res.body.merchant === 'string' &&
        typeof res.body.amount === 'number'
    )
  );

  checks.push(
    await verifyEndpointContract(
      'POST /api/ai-purchase-insights returns deterministic fallback under <3 tx',
      purchaseInsightsHandler,
      {
        method: 'POST',
        body: {
          recentTransactions: [
            { merchant: 'Tealive', category: 'Food & Dining', amount: 12.5, date: new Date().toISOString() },
          ],
        },
        headers: {},
      },
      (res) => res.statusCode === 200 && res.body?.success === true && res.body.engine === 'smart-pattern-agent'
    )
  );

  const passed = checks.filter((c) => c.passed).length;
  const failed = checks.length - passed;
  return {
    passed,
    failed,
    allPassed: failed === 0,
    checks,
  };
}

if (require.main === module) {
  runHandlerSmokeSuite().then((result) => {
    for (const check of result.checks) {
      console.log(`${check.passed ? 'PASS' : 'FAIL'} | ${check.name} (${check.statusCode}) - ${check.detail}`);
    }
    console.log(`Summary: ${result.passed}/${result.checks.length} passed`);
    if (!result.allPassed) process.exit(1);
  });
}

module.exports = {
  verifyEndpointContract,
  runHandlerSmokeSuite,
};
