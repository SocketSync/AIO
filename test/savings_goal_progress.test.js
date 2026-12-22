const test = require('node:test');
const assert = require('node:assert/strict');
const {
  remainingAmount,
  completionPercentage,
  progressFraction,
  isCompleted,
} = require('../web/savings_goal.js');

function closeTo(actual, expected, epsilon) {
  assert.ok(Math.abs(actual - expected) <= epsilon, `expected ${actual} close to ${expected} within ${epsilon}`);
}

test('zero progress: 0 / 1000 -> ratio 0.0, remaining 1000, not completed', () => {
  assert.strictEqual(progressFraction(1000, 0), 0);
  assert.strictEqual(completionPercentage(1000, 0), 0);
  assert.strictEqual(remainingAmount(1000, 0), 1000);
  assert.strictEqual(isCompleted(1000, 0), false);
});

test('partial integer: 250 / 1000 -> ratio 0.25, remaining 750', () => {
  assert.strictEqual(progressFraction(1000, 250), 0.25);
  assert.strictEqual(completionPercentage(1000, 250), 25);
  assert.strictEqual(remainingAmount(1000, 250), 750);
  assert.strictEqual(isCompleted(1000, 250), false);
});

test('partial decimal: 333.33 / 1000 -> floating-point tolerance', () => {
  closeTo(progressFraction(1000, 333.33), 0.3333, 1e-4);
  closeTo(completionPercentage(1000, 333.33), 33.33, 0.01);
  closeTo(remainingAmount(1000, 333.33), 666.67, 0.01);
  assert.strictEqual(isCompleted(1000, 333.33), false);
});

test('complete exact: 1000 / 1000 -> ratio 1.0, remaining 0, completed', () => {
  assert.strictEqual(progressFraction(1000, 1000), 1);
  assert.strictEqual(completionPercentage(1000, 1000), 100);
  assert.strictEqual(remainingAmount(1000, 1000), 0);
  assert.strictEqual(isCompleted(1000, 1000), true);
});

test('over-funded: 1200 / 1000 -> ratio clamped 1.0, remaining 0, completed', () => {
  assert.strictEqual(progressFraction(1000, 1200), 1);
  assert.strictEqual(completionPercentage(1000, 1200), 100);
  assert.strictEqual(remainingAmount(1000, 1200), 0);
  assert.strictEqual(isCompleted(1000, 1200), true);
});

test('invalid: zero target 100 / 0 -> no crash, ratio 0', () => {
  assert.strictEqual(progressFraction(0, 100), 0);
  assert.strictEqual(completionPercentage(0, 100), 0);
  assert.strictEqual(remainingAmount(0, 100), 0);
});

test('invalid: zero target 0 / 0 -> no crash, ratio 0', () => {
  assert.strictEqual(progressFraction(0, 0), 0);
  assert.strictEqual(completionPercentage(0, 0), 0);
  assert.strictEqual(remainingAmount(0, 0), 0);
  assert.strictEqual(isCompleted(0, 0), true);
});

test('invalid: negative current -50 / 1000 -> no crash, ratio floored at 0', () => {
  assert.strictEqual(progressFraction(1000, -50), 0);
  assert.strictEqual(completionPercentage(1000, -50), 0);
  assert.strictEqual(remainingAmount(1000, -50), 1050);
  assert.strictEqual(isCompleted(1000, -50), false);
});

test('invalid: negative target 100 / -500 -> no crash, ratio 0', () => {
  assert.strictEqual(progressFraction(-500, 100), 0);
  assert.strictEqual(completionPercentage(-500, 100), 0);
  assert.strictEqual(remainingAmount(-500, 100), 0);
  assert.strictEqual(isCompleted(-500, 100), false);
});

test('invalid: NaN current -> no crash, clamped to 0', () => {
  assert.strictEqual(progressFraction(1000, NaN), 0);
  assert.strictEqual(completionPercentage(1000, NaN), 0);
  assert.strictEqual(remainingAmount(1000, NaN), 0);
  assert.strictEqual(isCompleted(1000, NaN), false);
});

test('invalid: null current -> no crash, treated as 0', () => {
  assert.strictEqual(progressFraction(1000, null), 0);
  assert.strictEqual(remainingAmount(1000, null), 1000);
  assert.strictEqual(isCompleted(1000, null), false);
});

test('invalid: Infinity current -> clamped to 0 (defensive, no Infinity leak)', () => {
  assert.strictEqual(progressFraction(1000, Infinity), 0);
  assert.strictEqual(completionPercentage(1000, Infinity), 0);
  assert.strictEqual(remainingAmount(1000, Infinity), 0);
  assert.strictEqual(isCompleted(1000, Infinity), false);
});
