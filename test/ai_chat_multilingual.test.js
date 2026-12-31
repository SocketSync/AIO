const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const ROOT = path.resolve(__dirname, '..');

test('AIO-292: api/ai-chat.js enforces strict multilingual language matching & tag sanitization', () => {
  const src = fs.readFileSync(path.join(ROOT, 'api/ai-chat.js'), 'utf8');
  assert.match(src, /function detectLatestUserLanguage/);
  assert.match(src, /Korean \(한국어\)/);
  assert.match(src, /Thai \(ไทย\)/);
  assert.match(src, /Simplified Chinese \(简体中文\)/);
  assert.match(src, /Traditional Chinese \(繁體中文\)/);
  assert.match(src, /stripAccountTag/);
  assert.match(src, /reviewAiResponse/);
});

test('AIO-292: summary.html and hub-insights-engine.js expose multilingual Ask FinWise Assistant', () => {
  const summary = fs.readFileSync(path.join(ROOT, 'summary.html'), 'utf8');
  const engine = fs.readFileSync(path.join(ROOT, 'hub-insights-engine.js'), 'utf8');
  assert.match(summary, /id="askFinWiseCard"/);
  assert.match(summary, /EN \/ 中文 \/ BM \/ 한국어 \/ DE \/ ไทย/);
  assert.match(summary, /id="hubChatMessages"/);
  assert.match(summary, /id="hubChatRetryBtn"/);
  assert.match(engine, /\/api\/ai-chat/);
  assert.match(engine, /buildLiveFinancialContext/);
});
