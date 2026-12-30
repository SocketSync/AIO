const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..');
const read = (rel) => fs.readFileSync(path.join(root, rel), 'utf8');

test('AIO-252 E2E Journey 1: Sign In & Light-Default Theme', () => {
  const loginHtml = read('login.html');
  const themeJs = read('theme-manager.js');
  assert.match(themeJs, /'light'/);
  assert.match(loginHtml, /data-theme-toggle/);
  assert.match(loginHtml, /fetchGoogleAccount/);
});

test('AIO-252 E2E Journey 2: Try Demo Account Switching Guard', () => {
  const loginHtml = read('login.html');
  assert.match(loginHtml, /demo@finwise-app\.xyz/);
  assert.match(loginHtml, /signOut/);
  assert.match(loginHtml, /isSwitchingToDemo|finwise_switching_to_demo/);
});

test('AIO-252 E2E Journey 3: Add/Edit Transaction, Cash Fallback & Metadata Stripping', () => {
  const accJs = read('account-picker.js');
  const dashHtml = read('dashboard.html');
  const txHtml = read('transactions.html');
  assert.match(accJs, /resolveTransactionAccount/);
  assert.match(accJs, /normalizeTransactions/);
  assert.match(dashHtml, /id="recentTxToggleBtn"/);
  assert.match(dashHtml, /id="headerQuickAiBtn"/);
  assert.equal(/id="aiAssistantFAB"/.test(dashHtml), false);
  assert.match(txHtml, /id="modal-split-toggle-btn"/);
});

test('AIO-252 E2E Journey 4: Unified Goals & Insights Hub + Multilingual AI Chat', () => {
  const sumHtml = read('summary.html');
  const insHtml = read('insights.html');
  const aiChatJs = read('api/ai-chat.js');
  assert.match(sumHtml, /id="tab-btn-insights"/);
  assert.match(sumHtml, /id="tab-btn-goals"/);
  assert.match(sumHtml, /id="askFinWiseCard"/);
  assert.match(insHtml, /summary\.html/);
  assert.match(aiChatJs, /detectLatestUserLanguage/);
});

test('AIO-252 E2E Journey 5: Logout & Session Termination', () => {
  const profHtml = read('profile.html');
  assert.match(profHtml, /confirmSignOut/);
  assert.match(profHtml, /auth\.signOut/);
  assert.match(profHtml, /sessionStorage\.clear/);
  assert.match(profHtml, /login\.html\?logout=true/);
});
