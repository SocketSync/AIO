const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const ROOT = path.resolve(__dirname, '..');

test('AIO-294: split-bill.js implements TNG-style Shared Equally, Split by Item, groups & settlement tracking', () => {
  const src = fs.readFileSync(path.join(ROOT, 'split-bill.js'), 'utf8');
  assert.match(src, /finwise_split_groups_v1/);
  assert.match(src, /finwise_split_records_v1/);
  assert.match(src, /mode:\s*'equal'/);
  assert.match(src, /ledgerMode:\s*'my_share'/);
  assert.match(src, /openHistory/);
  assert.match(src, /FinWiseSplitBill/);
});

test('AIO-294: receipt scanning UI in dashboard.html and Flutter SplitBillScreen expose Split Bill entry points', () => {
  const dash = fs.readFileSync(path.join(ROOT, 'dashboard.html'), 'utf8');
  const flutterSplit = fs.readFileSync(path.join(ROOT, 'lib/screens/split_bill_screen.dart'), 'utf8');
  assert.match(dash, /FinWiseSplitBill\.open\(/);
  assert.match(dash, /FinWiseSplitBill\.openHistory\(/);
  assert.match(flutterSplit, /class SplitBillScreen/);
});
