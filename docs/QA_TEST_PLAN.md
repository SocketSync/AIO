# FinWise QA Test Plan & Verification Matrix (Sprints 1–3)

## 1. Core Functional Verification Cases

| ID | Module | Test Scenario | Expected Result |
| :--- | :--- | :--- | :--- |
| QA-01 | **Account Picker** | Open Select Account in Record/Edit Transaction, switch tabs (`All`, `Cash`, `Banks`, `Digital Banks`, `E-Wallets`), and search `Maybank`. | Fixed-height modal (`540px`) never shrinks/stretches; all BNM-licensed Malaysian banks & e-wallets render with logos; selecting updates only the active form. |
| QA-02 | **Per-Record Account Isolation** | Create two transactions with identical title & date; edit Bank on Row 1 from `Cash` to `Maybank`. | Only Row 1 updates to `Maybank` (filtered strictly by `tx.id`); Row 2 remains untouched. |
| QA-03 | **Persistence Across Logout** | Edit transaction bank, log out, clear session, log back in, and refresh (`F5`). | Saved bank badge persists from Supabase; `Details:` shows clean text with zero `[[fw_acc:...]]` raw metadata. |
| QA-04 | **Pre-Spend Decision Radar** | Tap `Can I buy...?` on Home Balance card and test prices across `Safe`, `Adjust`, and `Hold Off` ranges; tap `Log This Purchase Now`. | Instant traffic-light verdict updates accurately; CTA opens Add Transaction pre-filled with price, name, and category. |
| QA-05 | **Soft Light / Dark Mode** | Toggle Sun/Moon pill in header across Home, Goals, Insights, Transactions, and Profile; reload page. | Theme persists in `localStorage` without flash; all banners, filter pills, modals, and icons maintain crisp contrast. |
| QA-06 | **Goals & Inline Budget Edit** | Switch `Goals & Budget` / `Breakdown & AI` tabs; tap pencil icon on Monthly Budget Limit; tap `+ Emergency Fund (RM 5,000)` preset chip. | Tabs switch cleanly; inline budget updates bar immediately; preset pre-fills Add Goal modal. |
| QA-07 | **AI Insights & Forecast** | Toggle `3M` / `6M` forecast, hover/tap chart nodes, click `Refresh`, and submit an AI assistant prompt. | Legend shows `Actual Surplus`; floating tooltip appears; diagnostics reflect real DB goals/spend; AI bubble shows loading/response/clear states. |
| QA-08 | **Profile Accordion & Toast** | Expand a profile section, save changes, and change profile picture. | Inline Save collapses section and displays floating bottom toast; changing avatar reveals dynamic `Save Photo` pill in top-right header. |
