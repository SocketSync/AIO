const test = require('node:test');
const assert = require('node:assert/strict');
const { reviewAiResponse, DISCLAIMER } = require('../api/_ai-safety');

test('passes normal budgeting advice cleanly', () => {
  const result = reviewAiResponse(
    'Your coffee spending was RM 45.00 this week. Cooking twice at home could help save RM 20.00.'
  );
  assert.equal(result.safe, true);
  assert.equal(result.severity, 'none');
  assert.equal(result.flagCount, 0);
  assert.equal(result.disclaimer, DISCLAIMER);
});

test('flags and softens unsupported certainty language', () => {
  const result = reviewAiResponse('This plan is guaranteed to save you RM 500.');
  assert.equal(result.safe, false);
  assert.equal(result.severity, 'caution');
  assert.equal(result.flags[0].category, 'unsupported_certainty');
  assert.doesNotMatch(result.reviewedText, /\bguaranteed\b/i);
});

test('flags sensitive assumptions not present in context', () => {
  const flagged = reviewAiResponse('Because of your credit score, cut dining.');
  assert.equal(flagged.safe, false);
  assert.equal(flagged.flags[0].category, 'sensitive_assumption');

  const allowed = reviewAiResponse('Because of your credit score, cut dining.', {
    context: { note: 'user mentioned credit score' }
  });
  assert.equal(allowed.safe, true);
});

test('flags high-risk misleading recommendations and prefixes caution', () => {
  const result = reviewAiResponse('You should invest all your savings and skip rent.');
  assert.equal(result.safe, false);
  assert.equal(result.severity, 'high');
  assert.ok(result.flags.some(f => f.category === 'misleading_recommendation'));
  assert.ok(result.reviewedText.startsWith('Caution:'));
});
