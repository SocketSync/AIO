# FinWise Security Checklist Verification Report (`AIO-245`)

**Date:** 2026-12-30  
**Scope:** Authentication & session handling, Serverless API input validation, Secrets/Environment exposure, HTTP security headers, and Supabase Row Level Security (RLS).

---

## 1. Security Audit Results

| # | Control Area | Status | Evidence & Findings |
| :---: | :--- | :---: | :--- |
| 1 | **Serverless Method & Payload Validation** | PASS (Hardened) | All endpoints in `api/` enforce HTTP methods via `api/_validation.js` (`enforceMethod`) and reject oversized JSON bodies (`enforceBodySize`). Added missing 16 KB POST body limit to `api/investing-eod.js`. |
| 2 | **Cron Endpoint Authorization** | PASS (Fixed) | **Finding:** `GET /api/investing-eod?cron=1` could previously trigger Supabase service-role writes without verifying a bearer secret. **Fix:** Added `CRON_SECRET` Bearer token check returning HTTP `401 UNAUTHORIZED_CRON` when misauthenticated. |
| 3 | **Auth Credential Comparison** | PASS (Hardened) | **Finding:** `api/login.js` compared SHA-256 digests with `===`. **Fix:** Replaced with `crypto.timingSafeEqual` on equal-length UTF-8 buffers to prevent timing side-channels. |
| 4 | **Secrets & Environment Isolation** | PASS | `GEMINI_API_KEY`, `OPENAI_API_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `TWELVEDATA_API_KEY`, `EODHD_API_KEY`, and `ALPHA_VANTAGE_API_KEY` are read exclusively via `process.env` on the server. `api/config.js` exposes only the public Supabase URL and public anon key (safe with RLS). No private API keys committed in `api/` or client HTML/JS. |
| 5 | **HTTP Security Headers (`vercel.json`)** | PASS (Hardened) | Verified `X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN`, and `Referrer-Policy: strict-origin-when-cross-origin`. Added `Strict-Transport-Security` (1-year HSTS) and `Permissions-Policy` (restricting `camera`/`microphone` to `self` and disabling `geolocation`). |
| 6 | **Supabase Row Level Security (RLS)** | PASS | Verified `ENABLE ROW LEVEL SECURITY` and `auth.uid()` owner policies across `database/schema.sql`, `database/security_hardening_cia.sql`, `database/savings_goals_migration.sql`, `database/trip_and_split_migration.sql`, and `database/investing_migration.sql` (`profiles`, `transactions`, `savings_goals`, `categories`, `trip_groups`, `trip_group_transactions`, `transaction_split_offsets`, `investing_holdings`). |
| 7 | **XSS & Metadata Sanitization** | PASS | Client renderers (`dashboard.html`, `transactions.html`, `summary.html`, `hub-insights-engine.js`, `report-preview.js`) escape HTML entities via `escapeHtml()` and strip internal `[[fw_acc:...]]` tags before display/export. |
| 8 | **Session Isolation (Logout & Try Demo)** | PASS | Supabase `auth.signOut()` is invoked on sign-out, account deletion, and Demo switching (`login.html` checks active session email before entering Demo mode). |

---

## 2. Remediations Committed in This Branch
1. **`api/investing-eod.js`**: Enforced `enforceBodySize(req.body, 16 * 1024)` on `POST` and `CRON_SECRET` Bearer authentication on `?cron=1`.
2. **`api/login.js`**: Switched credential hash comparison to `crypto.timingSafeEqual`.
3. **`vercel.json`**: Added `Strict-Transport-Security` and `Permissions-Policy` global response headers.
4. **`test/security_checklist.test.js`**: Added automated security regression tests covering cron authorization, payload-size enforcement, constant-time login validation, and secret non-exposure on `api/config.js`.
