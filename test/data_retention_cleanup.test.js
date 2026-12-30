const test = require('node:test');
const assert = require('node:assert/strict');
const cleanup = require('../session-cleanup');

function createMockStorage(initial = {}) {
  const map = new Map(Object.entries(initial));
  return {
    get length() { return map.size; },
    key(i) { return Array.from(map.keys())[i] ?? null; },
    getItem(k) { return map.has(k) ? map.get(k) : null; },
    setItem(k, v) { map.set(k, String(v)); },
    removeItem(k) { map.delete(k); },
    clear() { map.clear(); },
    keys() { return Array.from(map.keys()); }
  };
}

test('AIO-244: purgeOnLogout preserves theme prefs and scrubs all session/PII caches', () => {
  const ls = createMockStorage({
    finwise_theme: 'dark',
    finwise_theme_mode: 'system',
    finwise_session: '{"active":true}',
    finwise_demo_mode: 'true',
    finwise_user_email: 'alice@example.com',
    finwise_transactions_alice_example_com: '[{"id":"1"}]',
    finwise_receipt_items_cache_alice_example_com: '{"id_1":[]}',
    finwise_category_cap_food_dining: '300',
    finwise_notifications_read: '["n1"]',
    finwise_tx_accounts_cache_v1: '{"1":"Maybank"}',
    'sb-vcxxsffdsznmqtpghrss-auth-token': 'secret-jwt'
  });
  let ssCleared = false;
  const ss = { clear() { ssCleared = true; } };

  cleanup.purgeOnLogout(ls, ss);

  assert.equal(ssCleared, true);
  assert.equal(ls.getItem('finwise_theme'), 'dark');
  assert.equal(ls.getItem('finwise_theme_mode'), 'system');
  assert.equal(ls.getItem('finwise_session'), null);
  assert.equal(ls.getItem('finwise_demo_mode'), null);
  assert.equal(ls.getItem('finwise_transactions_alice_example_com'), null);
  assert.equal(ls.getItem('finwise_receipt_items_cache_alice_example_com'), null);
  assert.equal(ls.getItem('finwise_category_cap_food_dining'), null);
  assert.equal(ls.getItem('finwise_tx_accounts_cache_v1'), null);
  assert.equal(ls.getItem('sb-vcxxsffdsznmqtpghrss-auth-token'), null);
});

test('AIO-244: purgeOnAccountDelete removes user from registry and scrubs all scoped data', () => {
  const ls = createMockStorage({
    finwise_theme_mode: 'light',
    finwise_user_accounts: JSON.stringify({
      'bob@example.com': { name: 'Bob' },
      'other@example.com': { name: 'Other' }
    }),
    'finwise_has_password_bob@example.com': 'true',
    finwise_user_avatar_bob_example_com: 'data:image/png;base64,abc',
    finwise_wallet_cards_bob_example_com: '[]',
    finwise_user_email: 'bob@example.com'
  });

  cleanup.purgeOnAccountDelete('bob@example.com', ls, { clear() {} });

  const remainingAccounts = JSON.parse(ls.getItem('finwise_user_accounts'));
  assert.equal(remainingAccounts['bob@example.com'], undefined);
  assert.ok(remainingAccounts['other@example.com']);
  assert.equal(ls.getItem('finwise_has_password_bob@example.com'), null);
  assert.equal(ls.getItem('finwise_user_avatar_bob_example_com'), null);
  assert.equal(ls.getItem('finwise_wallet_cards_bob_example_com'), null);
  assert.equal(ls.getItem('finwise_theme_mode'), 'light');
});
