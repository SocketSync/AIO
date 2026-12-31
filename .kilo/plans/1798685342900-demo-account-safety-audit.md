# Demo Account Safety & Live HTML Update Audit (Read-Only)

## Step 0 Git Status
- Branch: `aio-250-verify-demo-account-safety`
- Alignment vs `origin/main`: `0 0` (aligned per local ref; `git fetch origin` blocked by permissions, so remote freshness not re-verified)

## Audit Summary Table
| # | Area | Result |
|---|------|--------|
| 1 | Data Isolation & Session Cleanup | Partial |
| 2 | Non-Sensitive Data & Secrets | Pass |
| 3 | Destructive Modification Protection | Pass |
| 4 | Dual-Platform & public/ Mirror Parity | Pass |
| 5 | HTML Deploy & public/ Parity + Cache-Busting | Partial |

## Findings Table
| Severity | Platform | File & Line | Issue Summary | Recommended Fix |
|----------|----------|-------------|---------------|-----------------|
| Med | Deploy/HTML | root `*.html` JS/CSS imports | Only `account-picker.js?v=...` is cache-busted; most assets lack `?v=` query strings, risking stale cache on finwise-app.xyz | Add versioned query strings to all JS/CSS imports or set no-cache headers for HTML |
| Low | Docs | `DOMAIN_DEPLOYMENT_GUIDE.md:84` | Demo password `FinWise2026!` documented in repo (expected for shared demo, but credential exposure) | Keep demo-only; ensure rotation policy documented |
| Low | Supabase | `database/security_hardening_cia.sql`, `schema.sql` | RLS policies tracked in SQL, but live dashboard state not verifiable from repo | Verify `auth.uid() = user_id` policies are applied in Supabase dashboard |
| Low | Flutter | `lib/services/auth_service.dart:73` | Demo email hardcoded (expected for demo detection) | No change; document as intentional |
| Info | Deploy | `vercel.json` / `netlify.toml` | Vercel deploys `build/web` (Flutter), copying `public/*` to `build/web/legacy`; Netlify publishes root `.` | Confirm production host (Netlify vs Vercel) matches intended portal |

## HTML Deploy & public/ Parity Check
- Exact deploy target: Vercel → `build/web` (Flutter web), with `public/*` copied to `build/web/legacy`; Netlify → root `.` (publish `.`).
- Root vs `public/` mismatch: None detected for `dashboard.html`, `profile.html`, `index.html`, `login.html`, `session-cleanup.js`, `demo-dataset.js` (identical).
- Cache-busting status: Partial — only `account-picker.js?v=20261216c` versioned; no service worker present.

## Manual Dashboard Verification Needed
- Live Supabase RLS policies applied in dashboard (not just SQL files).
- Hosting dashboard deploy logs and active production target (Netlify vs Vercel).
- Hard refresh / incognito check on finwise-app.xyz for stale assets.
- Demo account deletion/protection behavior in live Supabase (RPC guards).
