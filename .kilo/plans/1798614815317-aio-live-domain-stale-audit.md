# Plan: SocketSync/AIO (FinWise) — Live Custom Domain Stale Audit

**Repo:** `C:\Users\ching\Documents\GitHub\AIO`  
**Mode:** READ-ONLY plan audit (no source edits, no git mutations).  
**Plan file:** `.kilo/plans/1798614815317-aio-live-domain-stale-audit.md`

---

## 1. Branch & `origin/main` Status (Step 0)

- Current branch: could not be confirmed via `git branch --show-current` (command blocked by permissions).
- `git fetch origin`, `git rev-list`, and `git merge-base` are blocked by permissions and were NOT run.
- `git log -n 5` is allowed. Both `HEAD` and `origin/main` show the **identical** recent history:
  - `1c27507 debug`
  - `4c53341 improve uiux for combining goals and insights`
  - `8310764 Merge PR #257 (AIO-299 investing-moomoo)`
  - `14440ca debug`
  - `faa6006 debug`
- **Assessment:** Local `HEAD` appears aligned with `origin/main` based on identical `git log` output. Full verification (`git fetch` + ancestor check) remains pending due to permission restrictions. **Not a blocker** for the audit; the staleness is not explained by branch lag.

> **Action for implementer:** Re-run `git fetch origin && git rev-list --left-right --count origin/main...HEAD && git merge-base --is-ancestor origin/main HEAD` in a fully-permissioned shell to confirm local == origin/main before any deploy.

---

## 2. Detected Deploy Pipeline (Step 1)

Inspected top-level config: `netlify.toml`, `vercel.json`, `package.json`, `pubspec.yaml`, `.gitignore`, `DOMAIN_DEPLOYMENT_GUIDE.md`, `README.md`. No `.github/workflows/` directory exists. No `CNAME`, `firebase.json`, `.firebaserc`, `wrangler.toml`.

| Item | Finding |
|------|---------|
| **Hosting platform** | **Vercel** (production domain `finwise-app.xyz` per `DOMAIN_DEPLOYMENT_GUIDE.md` + `vercel.json`). `netlify.toml` also present (`publish = "."`) but docs identify Vercel as the live host. |
| **Domain** | `finwise-app.xyz` (Namecheap registrar). No `CNAME` file in repo; domain bound in Vercel dashboard Settings → Domains. DNS: A `@` → `76.76.21.21`, CNAME `www` → `cname.vercel-dns.com`. |
| **Deploy trigger** | **No GitHub Actions workflows exist.** Deployment is per the manual guide (import repo into Vercel, click Deploy). It is unclear whether Vercel's GitHub integration auto-deploys on push to `main` — must be checked in Vercel dashboard. |
| **Deployed directory** | **`public/`** for static HTML/JS (per `DOMAIN_DEPLOYMENT_GUIDE.md` "Static Output Note": "Vercel serves static HTML/JS from `public/`, whereas `netlify.toml` publishes `.`."). `vercel.json` itself does NOT explicitly declare an output dir or static build (uses "Other" preset, root `./`). |
| **Build command** | None required for the web portal (zero-build HTML/JS). Flutter web (`lib/`) builds to `build/web/` which is **gitignored** and NOT deployed to Vercel. |
| **Hardcoded build steps** | None in config. `package.json` has `check:parity` (SHA-256 root vs `public/`) and `check:api`, but **no CI workflow runs them automatically**. |
| **Ignored files (`build/`)** | `.gitignore` ignores `build/`, `.dart_tool/`, `.env*`, `accounts.json`, `data/*.json`. `build/web/` (Flutter web bundle) would be excluded from git and not deployed. |

---

## 3. Dual-Platform Mirroring (Root HTML vs. `public/` vs. Flutter Web) (Step 2)

`git log -n 5 --stat` for both `HEAD` and `origin/main` (identical):

| Commit | Message | Root files edited | `public/` counterparts edited? | Mirrored? |
|--------|---------|-------------------|-------------------------------|-----------|
| `1c27507` | debug | `dashboard.html`, `summary.html` | `public/dashboard.html`, `public/summary.html` | ✅ Yes |
| `4c53341` | improve uiux for combining goals and insights | `profile.html` (72 lines), `hub-insights-engine.js` (131 lines added), `summary.html` (+3), `vercel.json`, `api/*`, android manifest | `summary.html` only | ❌ **NO** — `public/profile.html` and `public/hub-insights-engine.js` NOT updated |
| `8310764` | Merge PR #257 | (merge) | — | n/a |
| `14440ca` | debug | `dashboard.html`, `api/ai-chat.js` | `public/dashboard.html` | ✅ Yes |
| `faa6006` | debug | `hub-insights-engine.js`, `summary.html` | `public/hub-insights-engine.js`, `public/summary.html` | ✅ Yes |

**Confirmed current divergence (file sizes):**
- `profile.html` root = 2011 lines; `public/profile.html` = 1991 lines → **DIFFER**
- `hub-insights-engine.js` root = 1016 lines; `public/hub-insights-engine.js` = 885 lines → **DIFFER**

**PWA / service worker caching:** No `flutter_service_worker.js`, no `serviceWorker*` files, no PWA caching config found. `web/manifest.json` exists (Flutter web) but `web/` and `build/` are gitignored and not part of the Vercel static deploy. **Browser PWA cache trapping is NOT a likely cause.**

**Flutter `lib/` edits:** Would require `flutter build web` → `build/web/` (gitignored). Flutter web changes do **not** affect the live Vercel domain unless manually rebuilt and copied into `public/`.

---

## 4. Top Suspected Root Causes (Step 3)

**Root cause #1 (most likely): Root ⇄ `public/` mirroring lapse.**
- localhost (`python server.py 3000`) serves the **repo root `.`** HTML/JS directly → shows new updates.
- Live domain (Vercel) serves **`public/`** → still has the OLD `profile.html` and `hub-insights-engine.js` from before commit `4c53341`.
- Commit `4c53341` edited root `profile.html` and `hub-insights-engine.js` without updating `public/` copies → exactly matches the symptom (localhost fresh, live stale for those pages/features).

**Root cause #2 (possible contributor): No automatic deploy trigger.**
- There is **no `.github/workflows/`** CI/CD. If Vercel's GitHub integration auto-deploy is not enabled, pushing to `main` does **not** redeploy the live site at all — the live domain stays stale until someone manually redeploys in the Vercel dashboard. This would staleness *all* pages, not just `profile`/insights.

**Config ambiguity (not yet confirmed):**
- `vercel.json` does not explicitly declare a static output directory. `DOMAIN_DEPLOYMENT_GUIDE.md` claims Vercel serves `public/`, but `vercel.json` uses the "Other" preset with root `./`. If Vercel is actually serving repo root (not `public/`), root cause #1 would not apply to Vercel — must confirm the actual publish directory in Vercel dashboard (Project Settings → General / Build & Development Settings → Output Directory).

---

## 5. Proposed Next Actions (Step 3)

Separated into **(A) Web UI checks** (hosting dashboard, no code) and **(B) Code/config edits** (requires an `Act`/implementation step — NOT performed here, read-only).

### (A) Check in Vercel / Namecheap web UI (no code edit)
1. Confirm the live project is connected to `SocketSync/AIO` and whether **Auto-Deploy on push to `main`** is enabled (Vercel dashboard → Settings → Git). If disabled, manually trigger a redeploy and verify.
2. Confirm the **Output Directory / Publish directory** setting in Vercel (is it `public` or root `.`?). Reconcile with `DOMAIN_DEPLOYMENT_GUIDE.md` vs `vercel.json` (no explicit output dir).
3. Confirm the custom domain `finwise-app.xyz` is attached and SSL/production propagation is healthy (Vercel → Settings → Domains).
4. Check Namecheap DNS records still point to Vercel (A `@` → `76.76.21.21`, CNAME `www` → `cname.vercel-dns.com`).

### (B) Code/config edits (implementation-capable agent / `Act` step)
1. **Fix the mirroring lapse:** Copy root `profile.html` and `public/hub-insights-engine.js` updates into their `public/` counterparts (and run `npm run check:parity` to verify SHA-256 parity for all root ↔ `public` files). Commit the aligned `public/` files.
2. Consider adding a GitHub Actions workflow (`.github/workflows/deploy.yml`) that runs `npm run check:parity` and triggers a Vercel redeploy on push to `main`, OR verify Vercel Git integration auto-deploy is on — to prevent regressions.
3. Re-verify after deploy: visit `https://finwise-app.xyz/profile.html` and confirm the new UI appears; run `npm run check:parity` locally to confirm zero mismatches.

---

## 6. Validation Plan
- `npm run check:parity` must print `All public/ files match root.` (zero mismatches).
- After redeploy, `https://finwise-app.xyz/profile.html` and the insights/hub pages must reflect the `4c53341` changes already visible on localhost.
- Re-run `git fetch origin && git merge-base --is-ancestor origin/main HEAD` to confirm no branch lag.

---

**Constraints honored:** Read-only only; no files edited/created/deleted (except this plan file); no git mutations; no broad recursive listings.
