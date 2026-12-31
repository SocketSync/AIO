const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const splitOffset = require('../split-offset');

const ROOT = path.resolve(__dirname, '..');

test('AIO-295: Recent Transactions rows & detail views expose Split Bill shortcut across Web and Flutter', () => {
  const dashHtml = fs.readFileSync(path.join(ROOT, 'dashboard.html'), 'utf8');
  const txCardDart = fs.readFileSync(path.join(ROOT, 'lib/widgets/transaction_card.dart'), 'utf8');
  const dashDart = fs.readFileSync(path.join(ROOT, 'lib/screens/dashboard_screen.dart'), 'utf8');

  assert.match(dashHtml, /Edit or Split transaction/);
  assert.match(dashHtml, /FinWiseSplitOffset\.computeTxNetSummary/);
  assert.match(txCardDart, /Split Bill/);
  assert.match(txCardDart, /onSplitBill/);
  assert.match(dashDart, /SplitBillScreen\(initialTransaction:/);
});

test('AIO-295: split-offset formula parser accurately evaluates multi-entry paybacks', () => {
  const parsed = splitOffset.parsePaybackEntries('9.43');
  assert.equal(parsed.ok, true);
  assert.equal(parsed.total, 9.43);

  const multi = splitOffset.parsePaybackEntries('8*1.16+12');
  assert.equal(multi.ok, true);
  assert.equal(multi.total, 21.28);
});
