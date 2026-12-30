'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { runHandlerSmokeSuite, verifyEndpointContract } = require('../scripts/post_deploy_smoke_check');

test('AIO-262: post-deployment smoke suite passes all core serverless contracts', async () => {
  const result = await runHandlerSmokeSuite();
  assert.equal(result.allPassed, true, JSON.stringify(result.checks, null, 2));
  assert.equal(result.failed, 0);
  assert.equal(result.passed, 6);
});

test('AIO-262: verifyEndpointContract captures thrown errors cleanly without crashing runner', async () => {
  const outcome = await verifyEndpointContract(
    'broken handler check',
    async () => {
      throw new Error('simulated outage');
    },
    { method: 'GET', body: {}, headers: {} },
    () => true
  );
  assert.equal(outcome.passed, false);
  assert.match(outcome.detail, /simulated outage/);
});
