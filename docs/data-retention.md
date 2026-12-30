# FinWise Data Retention & Cleanup Policy (`AIO-244`)

## 1. Scope & Audit Summary
This document defines retention boundaries, storage lifecycles, and verified cleanup hooks across the FinWise Web Portal, Vercel Serverless API, Supabase Cloud PostgreSQL database, and Flutter mobile client.

### Stale-Data Leaks Identified & Fixed During Audit
| Finding | Risk | Remediation Implemented |
| :--- | :--- | :--- |
| `confirmSignOut()` preserved `finwise_transactions_*`, `finwise_receipt_items_cache_*`, and `finwise_tx_accounts_cache_v1` in `localStorage` | Shared-device cross-user data visibility after logout | Centralized `session-cleanup.js` (`purgeOnLogout`) scrubs all session, transaction, receipt, notification, cap, and Supabase auth keys while preserving only non-PII theme preferences |
| `confirmSignOut()` dropped `finwise_theme_mode` (3-state Light/Dark/System) | User appearance preference unexpectedly reset on sign-out | Added `finwise_theme_mode` to `PRESERVED_UI_PREF_KEYS` |
| `confirmDeleteProfile()` missed `finwise_demo_mode`, `finwise_receipt_items_cache_*`, `finwise_category_cap_*`, `finwise_notifications_*`, and `finwise_wallet_cards_*` | Residual local PII/preferences remained in browser storage after account deletion | Unified deletion cleanup under `FinWiseSessionCleanup.purgeOnAccountDelete(email)` |

---

## 2. Data Storage Inventory & Retention Rules

| Layer | Data Stored | Retention Window | Cleanup Trigger |
| :--- | :--- | :--- | :--- |
| **Supabase PostgreSQL** (`profiles`, `transactions`, `savings_goals`, `investing_holdings`) | Authoritative user ledger, budgets, goals, portfolio | Active lifetime of account | Immediate cascade purge via `delete_user_account()` RPC (with RLS fallback delete) on confirmed account deletion |
| **Supabase Auth** (`auth.users`, JWT refresh tokens) | Identity & OAuth/password sessions | Active session until logout / expiry | `supabaseClient.auth.signOut({ scope: 'local' })` on logout, Try Demo switch, or deletion |
| **Browser `localStorage` (Session & Ledger Caches)** | `finwise_session`, `finwise_user_*`, `finwise_transactions_*`, `finwise_receipt_items_cache_*`, `finwise_category_cap_*`, `finwise_notifications_*`, `finwise_wallet_cards_*`, `sb-*` | Active session only | Purged automatically by `FinWiseSessionCleanup.purgeOnLogout()` / `purgeOnAccountDelete()` |
| **Browser `localStorage` (Non-PII UI Preferences)** | `finwise_theme`, `finwise_theme_mode` | Persistent on device | Retained across sign-out; user-controlled |
| **Browser `sessionStorage`** | Ephemeral UI flags (`finwise_switching_to_demo`) | Browser tab lifetime | `sessionStorage.clear()` on logout and account deletion |
| **Vercel Serverless Memory Caches** (`api/ai-purchase-insights.js`, `api/investing-eod.js`) | Non-persistent hashed insight / EOD quote caches | 10–15 minute TTL (capped at 100 entries) | Automatic TTL eviction + serverless cold-start recycling |
| **Flutter `SharedPreferences`** | Weekend cap flag, theme preference, cached session metadata | Active app session | Cleared on `AuthService.signOut()` and `deleteAccount()` |

---

## 3. Verified Cleanup Hooks
1. **Sign Out (`profile.html` → `confirmSignOut`)**:
   - Calls `supabaseClient.auth.signOut({ scope: 'local' })`.
   - Invokes `FinWiseSessionCleanup.purgeOnLogout()` to scrub all user PII, transaction caches, receipt item caches, category caps, and `sb-*` auth tokens while retaining `finwise_theme` and `finwise_theme_mode`.
   - Clears `sessionStorage` and redirects to `login.html?logout=true`.
2. **Try Demo Account Switch (`login.html`)**:
   - Checks active Supabase session; if signed in as a non-demo user, explicitly calls `supabase.auth.signOut()` and clears cached user state before authenticating as `demo@finwise-app.xyz`.
3. **Permanent Account Deletion (`profile.html` → `confirmDeleteProfile` & Flutter `deleteAccount`)**:
   - Blocks deletion on Demo accounts (`demo@finwise-app.xyz`).
   - Requires explicit `"DELETE"` confirmation.
   - Executes `delete_user_account()` RPC (with RLS table-level fallback) followed by `signOut` and `FinWiseSessionCleanup.purgeOnAccountDelete(email)`.

## 4. Verification
- Automated cleanup tests in `test/data_retention_cleanup.test.js` verify `purgeOnLogout` and `purgeOnAccountDelete` retain theme keys and eliminate all session/PII keys.
- Complementary end-to-end deletion evidence is maintained in `docs/AIO-243_ACCOUNT_DELETION_VERIFICATION.md`.
