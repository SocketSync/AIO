# FinWise End-to-End Acceptance Testing Report (`AIO-252`)

**Date:** 2026-12-30  
**Base Commit:** `8310764` (`origin/main`)  
**Branch:** `test/AIO-252-e2e-acceptance-testing`  
**Automated Runners:** `scripts/run-e2e-acceptance.ps1` (executed locally) & `test/e2e_acceptance_journeys.test.js` (Node CI)

---

## 1. User Journey Pass/Fail Matrix

| Journey | Scenario Verified | Status | Evidence |
| :--- | :--- | :---: | :--- |
| **J1: Login & Theme** | First-visit theme defaults to Light; Sun/Moon toggle present in Sign In header; Email/password + Google OAuth flows active | **PASS (3/3)** | `theme-manager.js`, `login.html` |
| **J2: Try Demo Switch** | Active non-demo Supabase session signed out before entering `demo@finwise-app.xyz`; transition guard blocks premature redirect | **PASS (2/2)** | `login.html` (`isSwitchingToDemo` / `signOut`) |
| **J3: Add/Edit Transaction** | Global `Cash` fallback normalization; `[[fw_acc:...]]` sanitizer active; Quick AI docked in header (no FAB overlap); collapsible `Recent Transactions`; collapsed-by-default `Split / Payback` switch | **PASS (4/4)** | `account-picker.js`, `dashboard.html`, `transactions.html` |
| **J4: Insights & Reports** | Unified 2-tab Goals & Insights Hub (`Insights` + `Budget & Goals`); `insights.html` router; `3M`/`6M` Forecast SVG (`fill="none"`); multilingual `Ask FinWise Assistant` (`EN`/`ZH`/`BM`/`KO`/`DE`/`TH`) | **PASS (4/4)** | `summary.html`, `insights.html`, `hub-insights-engine.js`, `api/ai-chat.js` |
| **J5: Logout & Cleanup** | `confirmSignOut()` invokes `supabaseClient.auth.signOut`, clears `sessionStorage`, and redirects cleanly to `login.html?logout=true` | **PASS (2/2)** | `profile.html` |

---

## 2. Exact Command Execution Output

```text
> powershell -ExecutionPolicy Bypass -File scripts/run-e2e-acceptance.ps1

[PASS] J1-Login :: Theme defaults to light on first visit — theme-manager.js defaults to light when unset
[PASS] J1-Login :: Sign In header includes theme toggle — login.html renders Sun/Moon theme toggle
[PASS] J1-Login :: Email/password and Google OAuth present — login.html supports email/password login and Google OAuth
[PASS] J2-TryDemo :: Demo switch checks existing session & signs out non-demo user — login.html guards against stale user session before Demo login
[PASS] J2-TryDemo :: Demo transition guard prevents premature redirect — Transition flag present during Demo switch
[PASS] J3-Transactions :: Global Cash fallback resolver exists — account-picker.js normalizes missing/deleted accounts to Cash
[PASS] J3-Transactions :: Dashboard & Transactions strip [[fw_acc:...]] metadata — Sanitizer strips internal metadata tags before rendering
[PASS] J3-Transactions :: Dashboard Recent Transactions collapsible & Quick AI docked — Header Quick AI & collapsible Recent Transactions verified
[PASS] J3-Transactions :: Split / Payback uses switch toggle in Add/Edit modals — Collapsed-by-default switch toggle present in both modals
[PASS] J4-InsightsReport :: Unified 2-tab Goals & Insights Hub active — summary.html hosts Insights (with Ask FinWise) & Budget/Goals
[PASS] J4-InsightsReport :: insights.html cleanly routes to unified hub — Zero broken navigation links from insights.html
[PASS] J4-InsightsReport :: Forecast SVG prevents polygon fill & supports 3M/6M — Forecast line rendering and timeframe controls verified
[PASS] J4-InsightsReport :: Multilingual AI Chat endpoint supports EN/ZH/BM/KO/DE/TH — api/ai-chat.js enforces per-turn language matching across all 6 languages
[PASS] J5-Logout :: Profile sign-out calls Supabase signOut and clears sessionStorage — profile.html terminates Supabase & browser session cleanly
[PASS] J5-Logout :: Logout redirects to login.html?logout=true — User returned to Sign In screen on sign-out

E2E_ACCEPTANCE_SUMMARY: PASSED=15 FAILED=0 TOTAL=15
```

## 3. Blockers Found
- Zero functional blockers remaining across all 5 core end-to-end user journeys (`15/15 PASS`).
