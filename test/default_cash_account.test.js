const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const preview = require('../report-preview');

const ROOT = path.resolve(__dirname, '..');

test('AIO-296: unselected, empty, or null transaction accounts always resolve to Cash', () => {
  assert.equal(preview.resolveAccount({}), 'Cash');
  assert.equal(preview.resolveAccount({ account_name: null, account: '' }), 'Cash');
  assert.equal(preview.resolveAccount({ account_name: 'Hong Leong Bank' }), 'Hong Leong Bank');
  assert.equal(preview.resolveAccount({ accountName: 'Maybank [[fw_acc:{"id":"acc_bank_mbb"}]]' }), 'Maybank');
});

test('AIO-296: account-picker.js and web pages enforce Cash fallback globally', () => {
  const picker = fs.readFileSync(path.join(ROOT, 'account-picker.js'), 'utf8');
  const dash = fs.readFileSync(path.join(ROOT, 'dashboard.html'), 'utf8');
  const txPage = fs.readFileSync(path.join(ROOT, 'transactions.html'), 'utf8');

  assert.match(picker, /function resolveTransactionAccount/);
  assert.match(picker, /function normalizeTransactions/);
  assert.match(picker, /id:\s*'acc_cash'/);
  assert.match(dash, /FinWiseAccountPicker\.resolveTransactionAccount/);
  assert.match(txPage, /FinWiseAccountPicker\.resolveTransactionAccount/);
});
