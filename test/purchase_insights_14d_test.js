'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const {
  aggregate14DayPurchases,
  build14DayInsightPrompt,
} = require('../api/lib/purchase-insights-14d');

test('aggregate14DayPurchases filters trailing 14-day expenses and ranks trends', () => {
  const now = new Date('2026-12-18T12:00:00.000Z');
  const summary = aggregate14DayPurchases(
    [
      { type: 'income', amount: 5000, title: 'Salary', category: 'Salary', date: '2026-12-15T08:00:00.000Z' },
      { type: 'expense', amount: 100, title: 'Stale Spend', category: 'Shopping', date: '2026-11-30T08:00:00.000Z' },
      { type: 'expense', amount: 15.5, title: 'Tealive', category: 'Food & Dining', date: '2026-12-17T08:00:00.000Z' },
      { type: 'expense', amount: 12.5, title: 'Tealive', category: 'Food & Dining', date: '2026-12-10T08:00:00.000Z' },
      { type: 'expense', amount: 56, title: 'Jaya Grocer', category: 'Groceries', date: '2026-12-16T08:00:00.000Z' },
    ],
    { now }
  );

  assert.equal(summary.windowDays, 14);
  assert.equal(summary.transactionCount, 3);
  assert.equal(summary.totalSpent, 84);
  assert.equal(summary.dailyAverage, 6);
  assert.equal(summary.categoryTrends[0].category, 'Groceries');
  assert.equal(summary.categoryTrends[0].total, 56);
  assert.equal(summary.repeatMerchants.length, 1);
  assert.equal(summary.repeatMerchants[0].merchant, 'Tealive');
  assert.equal(summary.repeatMerchants[0].count, 2);
});

test('build14DayInsightPrompt strips unsafe characters and summarizes totals', () => {
  const summary = aggregate14DayPurchases([
    { type: 'expense', amount: 42, title: '<ZUS>\nCoffee', category: 'Food & Dining', date: new Date().toISOString() },
  ]);
  const prompt = build14DayInsightPrompt(summary, 'RM');

  assert.ok(!prompt.includes('<'));
  assert.ok(prompt.includes('Total Spent: RM 42.00 across 1 expenses'));
  assert.ok(prompt.includes('Food & Dining: RM 42.00'));
});
