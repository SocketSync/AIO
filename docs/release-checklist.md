# FinWise Production Release Checklist (`AIO-260`)

**Repository:** `SocketSync/AIO`  
**Release Target:** `v1.0.0` (Web Portal on Vercel + Flutter Mobile App `1.0.0+1`)  
**Production Domain:** `https://www.finwise-app.xyz`

---

## 1. Environment Variables & Secrets Gate (Vercel Production)
Verify all required variables exist in **Vercel → Project Settings → Environment Variables (Production)** and match `.env.example`:

- [ ] `GEMINI_API_KEY` — Active Google Gemini API key for `/api/ai-chat`, `/api/scan-receipt`, `/api/ai-purchase-insights`, and `/api/ai-monthly-summary` (Flash-Lite chain).
- [ ] `SUPABASE_URL` — Production Supabase project URL (`https://vcxxsffdsznmqtpghrss.supabase.co`).
- [ ] `SUPABASE_ANON_KEY` — Public anon key (safe for browser/mobile clients with RLS enforced).
- [ ] `SUPABASE_SERVICE_ROLE_KEY` — Server-only secret used by `/api/investing-eod?cron=1` for daily EOD price persistence (NEVER exposed to clients).
- [ ] `CRON_SECRET` — Bearer token protecting scheduled Vercel Cron invocations (`0 11 * * *` UTC = 7:00 PM MYT).
- [ ] `APP_URL` — Set to `https://www.finwise-app.xyz` (used for OAuth redirects and password-reset callback URLs).
- [ ] Market Data Key (at least one): `TWELVEDATA_API_KEY`, `EODHD_API_KEY`, `ALPHA_VANTAGE_API_KEY`, or `MARKET_API_KEY` + `MARKET_API_PROVIDER`.
- [ ] *(Optional fallback)* `OPENAI_API_KEY` — Secondary fallback for `/api/ai-chat`.
- [ ] Confirm `GET /api/config` returns ONLY `supabaseUrl`, `supabaseAnonKey`, and `appUrl` with zero private keys.

---

## 2. Database Migrations & Supabase RLS Gate
Run SQL scripts in `database/` in the exact order below on clean or staging Supabase environments before promoting:

1. [ ] `database/schema.sql` — Core tables (`profiles`, `categories`, `transactions`) + base RLS.
2. [ ] `database/savings_goals_migration.sql` — `savings_goals` table + owner RLS policies.
3. [ ] `database/trip_and_split_migration.sql` — `trip_groups`, `trip_group_transactions`, `transaction_split_offsets` + owner/demo RLS.
4. [ ] `database/investing_migration.sql` — `investing_holdings` portfolio table + RLS.
5. [ ] `database/security_hardening_cia.sql` — Hardened RLS policies & `delete_user_account()` RPC.
6. [ ] Verification queries:
   - [ ] Run `database/verify_clean_schema.sql` — confirm zero orphaned columns or broken constraints.
   - [ ] Run `database/verify_rls_policies.sql` — confirm `rowsecurity = true` on every public table and zero cross-tenant read/write leaks.
7. [ ] Confirm Supabase Auth redirect URLs include:
   - `https://www.finwise-app.xyz/dashboard.html`
   - `https://www.finwise-app.xyz/reset_password.html`
   - `io.supabase.finwise://login-callback`
   - `io.supabase.finwise://reset-password`

---

## 3. Security & Privacy Gate
- [ ] All endpoints in `api/*.js` enforce HTTP methods and payload size limits via `api/_validation.js`.
- [ ] `vercel.json` serves security headers (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Strict-Transport-Security`, `Permissions-Policy`).
- [ ] No private keys (`GEMINI_API_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `OPENAI_API_KEY`, `ATATT*`) committed to Git history or public assets.
- [ ] Demo account (`demo@finwise-app.xyz`) blocks permanent account deletion while real accounts execute full cloud + local purge.
- [ ] Privacy Policy (`privacy_policy.html` / `lib/screens/privacy_policy_screen.dart`) and AI Data Privacy disclosure (`profile.html`) are accessible from Sign In and Profile.

---

## 4. Build, Parity, Regression & E2E Quality Gates
Execute and verify green CI checks on the release commit:

- [ ] **API Syntax Check:** `npm run check:api` — passes with 0 syntax errors across all `api/*.js` files.
- [ ] **Root ↔ `public/` Parity Gate:** `npm run check:parity` — 0 SHA-256 mismatches across all mirrored HTML/JS files.
- [ ] **Serverless & Web Unit/Regression Tests:** `node --test test/*.test.js` — 100% pass.
- [ ] **Flutter Static Analysis & Unit/Widget Tests:** `flutter pub get && flutter analyze && flutter test` — 0 analyzer errors, 100% test pass.
- [ ] **Flutter Release Artifact:** `flutter build apk --release` (with `android.permission.INTERNET` verified in `android/app/src/main/AndroidManifest.xml` and production upload keystore configured in `android/key.properties` for Play Store).
- [ ] **E2E Acceptance Suite:** `scripts/run-e2e-acceptance.ps1` / `test/e2e_acceptance_journeys.test.js` — all 5 core user journeys pass (`Login`, `Try Demo`, `Add/Edit Transaction`, `Goals & Insights / AI Chat`, `Logout`).

---

## 5. Deployment Execution
- [ ] Merge all approved release PRs into `main` (never push unreviewed changes directly to `main`).
- [ ] Tag release commit: `git tag -a v1.0.0 -m "FinWise v1.0.0 Production Release"` and push tag.
- [ ] Verify Vercel production deployment completes with status **Ready** and active cron job `/api/investing-eod?cron=1` (`0 11 * * *`).
- [ ] Verify DNS & TLS certificate on `https://www.finwise-app.xyz` and `https://finwise-app.xyz`.

---

## 6. Post-Deploy Smoke Checks (Within 15 Minutes of Deploy)
- [ ] `GET https://www.finwise-app.xyz/api/version` → HTTP `200`.
- [ ] `GET https://www.finwise-app.xyz/api/config` → HTTP `200` (anon key only).
- [ ] **Sign In Page:** Opens in **Light Mode** by default on fresh browser; Sun/Moon toggle animates smoothly and persists across reload.
- [ ] **Try Demo Flow:** Signing into a real account, refreshing, and tapping **Try Demo** cleanly signs out the previous user and opens `demo@finwise-app.xyz`.
- [ ] **Transactions & Accounts:** Adding a transaction defaults to `Cash`, displays zero raw `[[fw_acc:...]]` tags, and editing one record leaves sibling records untouched.
- [ ] **Goals & Insights Hub:** Both `Insights` and `Budget & Goals` tabs load cleanly; `Ask FinWise Assistant` responds in the exact user language (`EN` / `中文` / `BM` / `한국어` / `DE` / `ไทย`).
- [ ] **Investing Module:** `/investing` loads holdings and displays EOD sync timestamp.
- [ ] **Logout:** Signing out from `Profile` terminates Supabase session, clears user caches, preserves theme preference, and redirects to `login.html?logout=true`.

---

## 7. Rollback & Incident Recovery Plan
1. **Immediate Web/API Rollback (< 2 minutes):**
   - Open **Vercel Dashboard → Deployments**, select the previous known-good production deployment, and click **Promote to Production (Instant Rollback)**.
2. **Git History Rollback (if hotfix needed):**
   - Run `git revert <bad_merge_commit> -m 1` on a hotfix branch, open a PR to `main`, and verify CI before merging (never force-push `main`).
3. **Database Rollback Policy:**
   - All migrations in `database/` are additive (`CREATE TABLE IF NOT EXISTS`, `ADD COLUMN IF NOT EXISTS`). Do **not** drop tables during an incident; disable the faulty feature flag/route first and restore from Supabase Point-in-Time Recovery (PITR) only if data corruption is confirmed.
4. **Secret Compromise Response:**
   - Immediately rotate `GEMINI_API_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, or `CRON_SECRET` in the provider dashboard + Vercel Environment Variables and trigger a redeploy.
