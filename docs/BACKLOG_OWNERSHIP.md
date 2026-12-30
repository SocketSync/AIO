# FinWise Final Backlog & Release Ownership Matrix (`AIO-275`)

This document establishes clear, unambiguous engineering and QA ownership for **Sprint 4 (Final Polish & Release Readiness)** and ongoing maintenance across `SocketSync/AIO`. All GitHub handles below are verified repository contributors and mirrored in [`.github/CODEOWNERS`](../.github/CODEOWNERS).

---

## Team Directory (Verified GitHub Contributors)

| Contributor | GitHub Handle | Primary Ownership Focus |
|---|---|---|
| Sheng Yang | `@shengyang19` | Web Portal UI/UX, Theme Engine, Dashboard, Demo Dataset, AI Chat & Release Integration |
| Kwei | `@kwei05` | Backend / Serverless APIs (`api/`), Gemini Integration, Receipt OCR & Simulator Engine |
| Edwin | `@edwinoo05` | Flutter Cross-Platform App (`lib/`), Auth Flows, Transactions & Automated Testing |
| Ching Qi Yan | `@chingqiyan` | Design System, Goals/Budgets UX, Split Bills, Documentation & Presentation Assets |

---

## Sprint 4 Final Backlog Ownership

| Jira Key | Backlog Item | Primary Owner | Verification / QA Owner | Key Deliverables | Release Sign-Off |
|---|---|---|---|---|---|
| `AIO-56` | Refine UI/UX & Animations based on Beta Feedback | `@shengyang19` | `@chingqiyan` | `css/finwise-theme.css`, modal enter/exit animations, progress bar transitions, accordion transitions, `prefers-reduced-motion` guard | Ready for Review |
| `AIO-267` | Prepare Demo Dataset | `@shengyang19` | `@kwei05` | `demo-dataset.js`, `scripts/seed-demo.js`, Demo-only Reset buttons in `profile.html` & `dashboard.html`, `summary.html` / `insights.html` demo hydration | Ready for Review |
| `AIO-268` | Prepare Presentation Screenshots | `@shengyang19` | `@chingqiyan` | `scripts/capture-screenshots.mjs`, `docs/screenshots/README.md` (Light & Dark × Mobile `390×844` & Desktop `1280×720` across 6 flows) | Ready for Review |
| `AIO-275` | Assign Final Backlog Ownership | `@shengyang19` | `@kwei05` | `.github/CODEOWNERS`, `docs/BACKLOG_OWNERSHIP.md` | Ready for Review |

---

## Module-Level Ownership & Maintenance Matrix

| FinWise Module | Core Paths | Primary Owner | Backup / Reviewer | Release Verification Scope |
|---|---|---|---|---|
| **Dashboard & Ledger** | `dashboard.html`, `transactions.html`, `currency-utils.js`, `public/` | `@shengyang19` | `@edwinoo05` | Hero balance overflow (`RM 125,000+`), `Can I buy...?` radar, zero `[[fw_acc:...]]` leakage, root ↔ `public/` SHA-256 parity |
| **Theme & Design System** | `theme-manager.js`, `css/finwise-theme.css`, `css/finwise-ui-tokens.css` | `@shengyang19` | `@chingqiyan` | Default Light mode on first load, 3-state `Light / Dark / System` switch, View Transitions reveal, `prefers-reduced-motion` |
| **Quick AI & Insights** | `insights.html`, `api/ai-chat.js`, `api/scan-receipt.js`, `api/ai-purchase-insights.js` | `@kwei05` | `@shengyang19` | Active Gemini Flash-Lite model ID, client receipt compression, live context injection, Cash Flow Forecast `3M`/`6M` SVG |
| **Goals, Split Bills & Accounts** | `summary.html`, `split-bill.js`, `account-picker.js`, `category-picker.js`, `demo-dataset.js` | `@chingqiyan` | `@shengyang19` | TNG-style Split Bill (Equal & By Item), Malaysian BNM banks & e-wallets logos, Cash fallback default, Demo dataset reset |
| **Profile & Authentication** | `profile.html`, `login.html`, `register.html`, `forgot_password.html`, `reset_password.html` | `@edwinoo05` | `@shengyang19` | Collapsed accordion sections, inline Save + auto-collapse, floating toast, Supabase Cloud auth & Demo Mode isolation |
| **Flutter Mobile Client** | `lib/`, `test/` | `@edwinoo05` | `@kwei05` | `flutter analyze`, `flutter test`, responsive layout & Supabase sync parity |
| **Docs, Scripts & Release QA** | `docs/`, `scripts/`, `.github/` | `@chingqiyan` | `@kwei05` | Screenshot capture guide, CODEOWNERS validity, pre-demo QA checklist |

---

## Pre-Release Sign-Off Protocol
1. Every PR touching owned paths automatically requests review from the assigned `CODEOWNERS`.
2. Any edit to root web assets (`*.html`, `*.js`, `css/*.css`) must maintain 100% SHA-256 parity with `public/` prior to merge.
3. Heavy offline benchmark/evaluation datasets (`src/data/benchmarks/`, `src/__tests__/datasets/`) must **never** be imported into the client runtime bundle.
4. Production deploys to `main` require green CI checks and review sign-off from the module's Verification Owner.
