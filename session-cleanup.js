/**
 * AIO-244: Centralized Data Retention & Session Cleanup Utility
 * Prevents stale PII/cache leakage across logout, account switch, and account deletion.
 */
(function (root) {
  'use strict';

  const PRESERVED_UI_PREF_KEYS = new Set([
    'finwise_theme',
    'finwise_theme_mode'
  ]);

  const SESSION_KEYS = [
    'finwise_session',
    'finwise_demo_mode',
    'finwise_user_email',
    'finwise_user_name',
    'finwise_user_id',
    'finwise_user_avatar',
    'finwise_auth_provider',
    'finwise_currency',
    'finwise_monthly_budget',
    'finwise_savings_goal',
    'finwise_user_phone',
    'finwise_user_occupation',
    'finwise_tx_accounts_cache_v1',
    'finwise_recent_tx_open'
  ];

  const VOLATILE_PREFIXES = [
    'sb-',
    'finwise_category_cap_',
    'finwise_notifications_',
    'finwise_notif_',
    'finwise_receipt_items_cache_',
    'finwise_split_',
    'finwise_wallet_cards_',
    'finwise_trip_groups_',
    'finwise_investing_'
  ];

  function emailSlug(email) {
    return String(email || '').toLowerCase().trim().replace(/[^a-z0-9]/g, '_');
  }

  function isSupabaseAuthKey(key) {
    if (!key) return false;
    return key.startsWith('sb-') || key.includes('supabase') || key.includes('auth-token');
  }

  function isVolatileUserKey(key) {
    if (!key) return false;
    return VOLATILE_PREFIXES.some((prefix) => key.startsWith(prefix)) || isSupabaseAuthKey(key);
  }

  function purgeOnLogout(storage, sessionStore) {
    const ls = storage || (typeof localStorage !== 'undefined' ? localStorage : null);
    const ss = sessionStore || (typeof sessionStorage !== 'undefined' ? sessionStorage : null);
    if (!ls) return { removedKeys: [] };

    const removedKeys = [];
    const allKeys = [];
    for (let i = 0; i < ls.length; i++) {
      const k = ls.key(i);
      if (k) allKeys.push(k);
    }

    for (const key of allKeys) {
      if (PRESERVED_UI_PREF_KEYS.has(key)) continue;
      if (
        SESSION_KEYS.includes(key) ||
        isVolatileUserKey(key) ||
        key.startsWith('finwise_transactions_') ||
        key.startsWith('finwise_user_avatar_')
      ) {
        ls.removeItem(key);
        removedKeys.push(key);
      }
    }

    if (ss && typeof ss.clear === 'function') {
      try { ss.clear(); } catch (_) {}
    }

    return { removedKeys };
  }

  function purgeOnAccountDelete(email, storage, sessionStore) {
    const ls = storage || (typeof localStorage !== 'undefined' ? localStorage : null);
    const ss = sessionStore || (typeof sessionStorage !== 'undefined' ? sessionStorage : null);
    if (!ls) return { removedKeys: [] };

    const cleanEmail = String(email || '').toLowerCase().trim();
    const slug = emailSlug(cleanEmail);
    const removedKeys = [];

    // Remove deleted user entry from local account registry if present
    try {
      const rawAccounts = ls.getItem('finwise_user_accounts');
      if (rawAccounts && cleanEmail) {
        const accounts = JSON.parse(rawAccounts);
        if (accounts && typeof accounts === 'object' && Object.prototype.hasOwnProperty.call(accounts, cleanEmail)) {
          delete accounts[cleanEmail];
          ls.setItem('finwise_user_accounts', JSON.stringify(accounts));
        }
      }
    } catch (_) {}

    const scopedTargets = slug
      ? [
          `finwise_transactions_${slug}`,
          `finwise_receipt_items_cache_${slug}`,
          `finwise_user_avatar_${slug}`,
          `finwise_has_password_${cleanEmail}`,
          `finwise_wallet_cards_${slug}`,
          `finwise_notifications_${slug}`
        ]
      : [];

    for (const key of scopedTargets) {
      if (ls.getItem(key) !== null) {
        ls.removeItem(key);
        removedKeys.push(key);
      }
    }

    const logoutRes = purgeOnLogout(ls, ss);
    for (const k of logoutRes.removedKeys) {
      if (!removedKeys.includes(k)) removedKeys.push(k);
    }

    return { removedKeys };
  }

  const api = {
    PRESERVED_UI_PREF_KEYS,
    SESSION_KEYS,
    VOLATILE_PREFIXES,
    emailSlug,
    purgeOnLogout,
    purgeOnAccountDelete
  };

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = api;
  }
  if (root) {
    root.FinWiseSessionCleanup = api;
  }
})(typeof window !== 'undefined' ? window : globalThis);
