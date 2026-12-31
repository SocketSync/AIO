/**
 * AIO-309: Fix Add Transaction mobile Date input layout asymmetry on iOS Safari
 * Regression test verifying dashboard.html and transactions.html date inputs
 * enforce strict box-sizing, full-width containment, and iOS Safari appearance resets.
 */
'use strict';

const fs = require('fs');
const path = require('path');
const assert = require('assert');

const ROOT = path.resolve(__dirname, '..');

function assertDateInputRules(relPath) {
  const html = fs.readFileSync(path.join(ROOT, relPath), 'utf8');
  const dateTagMatches = html.match(/<input\b[^>]*type="date"[^>]*>/g) || [];
  assert(dateTagMatches.length > 0, `${relPath} must contain at least one <input type="date">`);

  for (const tag of dateTagMatches) {
    const requiredClasses = ['fw-date-input', 'w-full', 'max-w-full', 'min-w-0', 'box-border', 'block', 'appearance-none', 'text-left'];
    for (const cls of requiredClasses) {
      assert(tag.includes(cls), `${relPath} date input missing required iOS Safari class "${cls}": ${tag}`);
    }
  }
}

assertDateInputRules('dashboard.html');
assertDateInputRules('transactions.html');
console.log('AIO-309 iOS Safari date input layout regression tests passed!');