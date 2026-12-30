'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const {
  escapeHtml,
  sanitizeUrl,
  sanitizePayloadObject,
} = require('../api/lib/xss-sanitizer');

test('AIO-247: escapeHtml neutralizes script tags, quotes, and backticks', () => {
  const dirty = `<script>alert("xss" & '1' + \`2\`)</script>`;
  const clean = escapeHtml(dirty);
  assert.equal(
    clean,
    '&lt;script&gt;alert(&quot;xss&quot; &amp; &#39;1&#39; + &#96;2&#96;)&lt;/script&gt;'
  );
  assert.equal(escapeHtml(null), '');
  assert.equal(escapeHtml(undefined), '');
});

test('AIO-247: sanitizeUrl blocks javascript, vbscript, data:text/html, and obfuscated schemes', () => {
  assert.equal(sanitizeUrl('javascript:alert(1)'), '');
  assert.equal(sanitizeUrl('  JaVa\tScRiPt\n:alert(1)'), '');
  assert.equal(sanitizeUrl('vbscript:msgbox(1)'), '');
  assert.equal(sanitizeUrl('data:text/html,<script>alert(1)</script>'), '');
  assert.equal(sanitizeUrl('data:application/xhtml+xml;base64,PHNjcmlwdD4='), '');
  assert.equal(sanitizeUrl('https://finwise-app.xyz/dashboard'), 'https://finwise-app.xyz/dashboard');
  assert.equal(sanitizeUrl('/transactions.html'), '/transactions.html');
  assert.equal(sanitizeUrl('#receipts'), '#receipts');
});

test('AIO-247: sanitizePayloadObject recursively strips inline event handlers and escapes strings', () => {
  const payload = {
    merchant: '<img src=x onerror=alert(1)>Cafe',
    nested: {
      note: 'hello onclick=steal() world',
      amount: 18.5,
      verified: true,
    },
    items: ['<b>Milk</b>', null, 42],
  };

  const sanitized = sanitizePayloadObject(payload);
  assert.ok(!sanitized.merchant.includes('<img'));
  assert.ok(!sanitized.merchant.toLowerCase().includes('onerror='));
  assert.ok(!sanitized.nested.note.toLowerCase().includes('onclick='));
  assert.equal(sanitized.nested.amount, 18.5);
  assert.equal(sanitized.nested.verified, true);
  assert.equal(sanitized.items[0], '&lt;b&gt;Milk&lt;/b&gt;');
  assert.equal(sanitized.items[1], null);
  assert.equal(sanitized.items[2], 42);
});
