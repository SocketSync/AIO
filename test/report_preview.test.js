const test = require('node:test');
const assert = require('node:assert/strict');
const preview = require('../report-preview');

test('AIO-238: computes filtered totals, category shares, and sanitized rows', () => {
  const model = preview.computeReportPreviewModel([
    { id: '1', type: 'income', amount: 6000, category: 'Salary', description: 'Monthly Salary [[fw_acc:{"id":"acc_mbb"}]]', account_name: 'Maybank', date: '2026-12-01' },
    { id: '2', type: 'expense', amount: 300, category: 'Food & Dining', description: 'Dinner', date: '2026-12-10' },
    { id: '3', type: 'expense', amount: 100, category: 'Transportation', description: 'Grab', account_name: 'TNG eWallet', date: '2026-12-12' },
    { id: '4', type: 'expense', amount: 999, category: 'Shopping', description: 'Out of range', date: '2026-11-20' }
  ], { startDate: '2026-12-01', endDate: '2026-12-31', currency: 'RM' });

  assert.equal(model.valid, true);
  assert.equal(model.totalIncome, 6000);
  assert.equal(model.totalExpenses, 400);
  assert.equal(model.netCashflow, 5600);
  assert.equal(model.savingsRate, 93);
  assert.equal(model.rows.length, 3);
  assert.equal(model.rows[2].description, 'Monthly Salary');
  assert.equal(model.rows[1].account, 'Cash');
  assert.equal(model.categoryBreakdown[0].category, 'Food & Dining');
  assert.equal(model.categoryBreakdown[0].sharePct, 75);
});

test('AIO-238: rejects invalid date ranges and exports clean CSV', () => {
  const bad = preview.computeReportPreviewModel([], { startDate: '2026-12-31', endDate: '2026-12-01' });
  assert.equal(bad.valid, false);

  const ok = preview.computeReportPreviewModel([
    { id: '1', type: 'expense', amount: 15.5, category: 'Food & Dining', description: 'Nasi Lemak', account_name: 'Cash', date: '2026-12-15' }
  ], { startDate: '2026-12-01', endDate: '2026-12-31' });
  const csv = preview.buildCsvFromModel(ok);
  assert.match(csv, /^Date,Description,Category,Account,Type,Amount/);
  assert.match(csv, /"2026-12-15","Nasi Lemak","Food & Dining","Cash","expense","15\.50"/);
});
