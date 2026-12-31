const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const ROOT = path.resolve(__dirname, '..');

test('AIO-293: all Gemini API endpoints use Flash-Lite and contain zero retired gemini-1.5-pro calls', () => {
  const endpoints = [
    'api/ai-chat.js',
    'api/ai-monthly-summary.js',
    'api/ai-purchase-insights.js',
    'api/scan-receipt.js'
  ];

  for (const rel of endpoints) {
    const src = fs.readFileSync(path.join(ROOT, rel), 'utf8');
    assert.match(src, /gemini-2\.5-flash-lite/, `${rel} must include gemini-2.5-flash-lite`);
    assert.doesNotMatch(src, /gemini-1\.5-pro/i, `${rel} must not reference retired gemini-1.5-pro`);
    assert.match(src, /maxOutputTokens:\s*\d+/, `${rel} must enforce bounded maxOutputTokens`);
  }
});

test('AIO-293: web UI badges reflect active Flash-Lite branding instead of Gemini 1.5 Pro', () => {
  const dash = fs.readFileSync(path.join(ROOT, 'dashboard.html'), 'utf8');
  const summary = fs.readFileSync(path.join(ROOT, 'summary.html'), 'utf8');
  assert.doesNotMatch(dash, /Gemini 1\.5 Pro/i);
  assert.doesNotMatch(summary, /Gemini 1\.5 Pro/i);
  assert.match(dash, /Gemini Flash-Lite/);
  assert.match(summary, /Gemini Flash-Lite/);
});
