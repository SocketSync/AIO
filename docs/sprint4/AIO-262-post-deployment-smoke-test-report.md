# AIO-262: Post-Deployment Smoke Test Report

## 1. Execution Summary
- **Runner:** `scripts/post_deploy_smoke_check.js`
- **Automated Test:** `test/post_deploy_smoke_test.js` (`node:test`)
- **Target Release:** FinWise Web Portal & Serverless API (`v1.0.0`, base `17b9843`)

## 2. Smoke Check Matrix

| Check ID | Endpoint / Scenario | Expected Outcome | Result |
|---|---|---|---|
| SM-01 | `GET /api/version` | `200 OK`, `success: true`, numeric `version` | Pass |
| SM-02 | `GET /api/config` | `200 OK`, public `supabaseUrl` & `supabaseAnonKey`, zero `service_role` leak | Pass |
| SM-03 | `OPTIONS /api/scan-receipt` | `200 OK` with `Access-Control-Allow-Origin: *` | Pass |
| SM-04 | `GET /api/scan-receipt` | `405 Method Not Allowed`, `success: false` | Pass |
| SM-05 | `POST /api/scan-receipt` (demo mode) | `200 OK`, returns normalized merchant & numeric amount | Pass |
| SM-06 | `POST /api/ai-purchase-insights` (<3 tx) | `200 OK`, returns `smart-pattern-agent` deterministic fallback | Pass |

## 3. Live Production Checklist (Run After Vercel Deploy)
1. Execute `node scripts/post_deploy_smoke_check.js` in CI or locally before tagging a release.
2. Open `https://finwise-app.xyz/login.html` and verify email/password and Google OAuth redirect URIs load cleanly without console errors.
3. Upload a clear receipt image on `dashboard.html` → verify `/api/scan-receipt` extracts merchant, RM amount, category, and line items using Gemini 3.x fallback (`PR #215`).
4. Confirm dark/light theme toggle persists across `dashboard.html`, `transactions.html`, `insights.html`, and `profile.html`.
