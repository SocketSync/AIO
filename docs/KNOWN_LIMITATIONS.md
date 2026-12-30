# FinWise Known Limitations & Future Improvements

**Project:** FinWise (`SocketSync/AIO`)  
**Ticket:** AIO-270  
**Release:** `v1.0.0` (December 2026)  

## 1. AI OCR & Conversational AI Accuracy / Reliability
- **Thermal & Handwritten Receipts**: Faded, crumpled, skewed, or handwritten receipts may produce misread totals, merchant names, or line items. Users are always prompted to review and confirm extracted values before saving.
- **API Rate Limits & Latency**: Free/shared Gemini API quotas can occasionally trigger HTTP `429` or transient `503` spikes. FinWise mitigates this with a multi-model fallback chain (`3.5 Flash-Lite` → `3 Flash Preview` → `Flash-Lite Latest` → `2.5 Flash-Lite` → optional OpenAI `gpt-4o-mini`) and deterministic fallback insights (`smart-pattern-agent`), though response latency can increase during failover.
- **Non-Advisory Estimates**: Pre-spend estimates (e.g., typical meal prices in Malaysia) and AI-generated budgeting advice are approximate and educational only—never licensed financial, tax, or investment advice.

## 2. Platform & Cross-Device Boundaries
- **Flutter Web vs Native Android**: Camera permissions, Google Sign-In OAuth popups, and local file saving behave differently across Chromium Web, Safari, and Android APK builds.
- **Static Parity Maintenance**: The web portal serves static files from `public/` on Vercel and from the repository root on Netlify. Any HTML/JS update must be mirrored between both locations (`npm run check:parity`).
- **Device-Scoped Local Preferences**: Certain UX preferences and caches—such as AI insight history (up to 20 recent items), the weekend RM60 cap toggle, and budget warning threshold percent—are persisted locally (`SharedPreferences` / `localStorage`) rather than synced to Supabase PostgreSQL across devices.
- **Web Speech API Variance**: Voice input/output in the Web AI chat relies on browser Web Speech API support, which varies outside Chromium-based browsers.

## 3. Database & Offline Sync Limitations
- **No Automated Bank Feeds**: FinWise does not connect to Open Banking / DuitNow / FPX live bank feeds; transactions enter via manual entry, receipt OCR, or Split Bill creation.
- **Offline Fallback Semantics**: When offline, the client falls back to local in-memory/storage caches without full CRDT conflict resolution. Concurrent edits across two devices follow last-write-wins behavior once reconnected.
- **Demo Account Immutability**: The shared `demo@finwise-app.xyz` account blocks profile updates and deletion via database trigger (`trg_protect_demo_profile`) and RPC guards so the demo environment remains safe for all evaluators.

## 4. Known Minor / Deferred Issues (Tracked for Post-v1.0)
- **Major Package Upgrades Deferred**: Breaking major upgrades (`google_sign_in 6.x → 7.x`, `google_fonts 6.x → 9.x`, `file_saver 0.7 → 0.9`, `flutter_lints 5 → 6`, `cupertino_icons 1 → 2`) are deferred to `v2.0` to avoid introducing late regressions.
- **Currency Formatting Consistency**: While users can configure their preferred currency symbol, a few legacy analytics/simulator helper strings default to `RM` formatting.
- **CDN Runtime Dependency on Web**: The web portal loads Tailwind Play CDN and `@supabase/supabase-js@2` via HTTPS CDN; pre-compiling static CSS and pinning exact SRI hashes is queued for `v1.1`.
- **Live Demo Video**: `docs/AIO-54_FINAL_ARCHITECTURE_AND_DEMO_FLOW.md` contains the timed 5-minute demo script; final screen+voice recording link is captured separately prior to presentation.

## 5. Future Improvements Roadmap
- **v1.1 (Maintenance & DX)**: Patch dependency updates (`supabase_flutter`, `http`, `provider`, `uuid`), GitHub Actions CI running `flutter test` + `npm run check:api` + `npm run check:parity`, static compiled Tailwind bundle with SRI pins.
- **v1.2 (Cloud Sync & Engagement)**: Supabase table for cloud-synced AI insight history, FCM/Web push notifications for budget thresholds, recurring transaction auto-generation scheduler.
- **v2.0 (Ecosystem Expansion)**: Automated bank statement PDF importer, full multi-language UI localization (EN/ZH/BM), major Flutter plugin migrations, and collaborative household budgets.
