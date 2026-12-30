const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');

function loadFinWiseCurrency() {
  const code = fs.readFileSync('currency-utils.js', 'utf8');
  const context = { window: {} };
  vm.createContext(context);
  vm.runInContext(code, context);
  return context.window.FinWiseCurrency;
}

test('formatCurrency formats MYR/RM and international currencies', () => {
  const fw = loadFinWiseCurrency();
  assert.equal(fw.formatCurrency(1234.56, 'MYR'), 'RM 1,234.56');
  assert.equal(fw.formatCurrency(1234.56, 'USD'), '$ 1,234.56');
  assert.equal(fw.formatCurrency(1234.56, 'SGD'), 'S$ 1,234.56');
  assert.equal(fw.resolveSymbol('EUR'), '€');
});

test('formatCurrency handles signed, compact, and invalid inputs safely', () => {
  const fw = loadFinWiseCurrency();
  assert.equal(fw.formatCurrency(50, 'MYR', { signed: true }), '+RM 50.00');
  assert.equal(fw.formatCurrency(-50, 'MYR', { signed: true }), '-RM 50.00');
  assert.equal(fw.formatCurrency(2500, 'MYR', { compact: true }), 'RM 2.5K');
  assert.equal(fw.formatCurrency(1000000, 'MYR', { compact: true }), 'RM 1M');
  assert.equal(fw.formatCurrency(NaN, 'MYR'), 'RM 0.00');
  assert.equal(fw.formatCurrency(null, 'MYR'), 'RM 0.00');
  assert.equal(fw.formatNumber(1234.5), '1,234.50');
});
