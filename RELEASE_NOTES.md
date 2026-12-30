# FinWise `v1.0.0` Final Release Notes

**Release Date:** 27 December 2026  
**Repository:** `SocketSync/AIO`  
**Platforms:** Flutter (`Android` / `iOS` / `Web`), FinWise Web Portal, Vercel Serverless (`Node.js`), Supabase (`PostgreSQL` + `Auth`)

---

## Release Highlights
FinWise `v1.0.0` delivers a complete AI-powered personal finance companion built for Malaysia (`MYR / RM`):

### 1. Core Financial Tracking & Malaysian Localization
- Email/password and Google OAuth 2.0 authentication with session restoration and guarded routes.
- Full transaction CRUD with month filters, Dec→Jan year rollover, and persistent payment accounts (**Cash**, searchable **Malaysian Banks**, and **E-Wallets**).
- Savings Goals with client-derived remaining balance, completion percentage, overdue detection, and baseline vs. boosted **Scenario Comparison** (`AIO-227`).
- Web Portal **Split Bill** calculator for equal and itemized group receipts.

### 2. AI Capabilities (`Gemini 3.x`)
- **Smart Receipt AI (`/api/scan-receipt`):** Multimodal extraction of merchant, RM total, date, custom category, account, and line items with `gemini-3.5-flash-lite` → `gemini-3-flash-preview` → `gemini-flash-lite-latest` fallback, `MINIMAL` thinking config, `{ thought: true }` filtering, and dynamic `/v1beta/models` 404 discovery (`PR #215`).
- **14-Day AI Purchase Insights (`/api/ai-purchase-insights`):** Surfaces recurring merchants and actionable spending patterns.
- **Multilingual AI Copilot (`/api/ai-chat`):** Supports English, Simplified/Traditional Chinese, Bahasa Melayu, Korean, German, Thai, and Manglish code-switching grounded in live budget data.
- **Analytics & Recommendations:** Monthly spending trend bars (`AIO-221`), unusual spending & duplicate charge detector (`AIO-224`), and prioritized AI action recommendations (`AIO-231`).

### 3. Data Portability, Privacy & Security
- Multi-format data export (`AIO-235`): formula-injection-safe **CSV**, full **JSON**, and **Markdown digest**.
- Dependency-free **PDF 1.4** monthly financial report generator (`AIO-236`).
- Multi-step permanent account deletion confirmation dialog (`AIO-242`).
- Web XSS sanitizer (`AIO-247`), sliding-window API abuse guard (`AIO-249`), automated E2E security & QA test suite (`AIO-55`), and post-deployment smoke runner (`AIO-262`).

### 4. Branding & Documentation
- Final master SVG app icon & cross-platform manifest (`AIO-254`).
- Adaptive light/dark vector splash graphic & widget (`AIO-255`).
- End-user guide & troubleshooting FAQ (`AIO-265`), 14-slide final presentation deck (`AIO-269`), and Sprint 4 beta feedback synthesis & SUS aggregator (`AIO-271`).

## Platform Compatibility & Environment Setup
- **Flutter SDK:** Dart `>=3.5.0 <4.0.0` (verified on Flutter toolchain with `pubspec.yaml` `1.0.0+1`).
- **Required Server Env Vars (Vercel):** `GEMINI_API_KEY`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `APP_URL` (optional: `OPENAI_API_KEY` Vision failover).

## Known Limitations
- Pre-existing analyzer warnings/errors in `lib/screens/dashboard_screen.dart` (`_showModuleInfo`) and `lib/screens/profile_screen.dart` (`widgets/global_feedback.dart` import) remain tracked separately on `main`.
- In-memory sliding-window rate limiting (`api/lib/abuse-guard.js`) applies per warm serverless instance; pair with Redis/edge rules for global multi-region enforcement.
- Older transactions created prior to account persistence (`AIO-287`/`AIO-288`) display empty account metadata until edited.
