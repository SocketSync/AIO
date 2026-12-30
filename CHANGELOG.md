# Changelog

All notable changes to **FinWise** (`SocketSync/AIO`) are documented in this file.

## Versioning Convention
FinWise uses **Semantic Versioning** (`MAJOR.MINOR.PATCH+BUILD`):
- **Flutter (`pubspec.yaml`)**: `1.0.0+1` (version name + build number)
- **Serverless API (`package.json`)**: `1.0.0`
- **Git Tags**: Annotated release tags prefixed with `v` (e.g., `v1.0.0`)

---

## [1.0.0] — 2026-12-27 (Sprint 4 Final Release)
### Added
- **Analytics & Planning**: Category spending trends (`AIO-222`), monthly spending trend aggregator & Material 3 bar chart card (`AIO-221`, `lib/widgets/spending_trend_chart.dart`), unusual spending spike/duplicate/large expense detector (`AIO-224`, `lib/services/unusual_spending_detector.dart`), budget threshold notifications UI & configurable warning chips (`AIO-225`), savings goal completion-date forecasting (`AIO-226`), and savings scenario comparison calculator & card (`AIO-227`, `lib/widgets/savings_scenario_comparison_card.dart`).
- **AI Governance & History**: AI action recommendation engine & interactive list (`AIO-231`, `lib/services/ai_action_recommendation_engine.dart`, `lib/widgets/ai_action_recommendations_list.dart`), local AI insight history panel (`AIO-232`), and deterministic AI response safety review filter across API and Flutter (`AIO-234`).
- **Export & Reporting**: Multi-format CSV (formula-safe), JSON, and Markdown exporter (`AIO-235`, `lib/services/financial_data_exporter.dart`) and dependency-free `%PDF-1.4` monthly financial report generator (`AIO-236`, `lib/services/pdf_monthly_report_generator.dart`).
- **Branding & UI Assets**: Master 1024×1024 SVG app icon, cross-platform manifest, and `FinWiseAppIconBadge` widget (`AIO-254`), plus vector splash screen graphic and adaptive light/dark `FinWiseSplashView` widget (`AIO-255`).
- **Legal, Security & Ops**: Terms of Use screen & web page (`AIO-241`), multi-step enhanced account deletion dialog (`AIO-242`, `lib/widgets/profile/enhanced_account_deletion_dialog.dart`), end-to-end account deletion verification with `savings_goals` purge (`AIO-243`), dependency vulnerability review (`AIO-246`), web XSS sanitizer utility (`AIO-247`, `api/lib/xss-sanitizer.js`), hardened API input validation across all 8 endpoints (`AIO-248`), sliding-window API abuse guard (`AIO-249`, `api/lib/abuse-guard.js`), end-to-end security & API QA suite (`AIO-55`, `test/e2e_security_api_qa_test.js`), production environment checklist & leak scanner (`AIO-256`), ordered clean-environment DB migration verifier (`AIO-257`), and post-deployment smoke check runner (`AIO-262`, `scripts/post_deploy_smoke_check.js`).
- **Final Documentation & Release**: Final system architecture diagrams (`AIO-264`), 5-minute end-to-end demo recording script (`AIO-54`), updated release `README.md` (`AIO-263`), end-user guide & quick-start FAQ (`AIO-265`, `docs/USER_GUIDE.md`, `docs/QUICK_START_FAQ.md`), 14-slide presentation deck & speaker notes (`AIO-269`), known limitations & roadmap (`AIO-270`), beta testing feedback report & SUS metric aggregator (`AIO-271`, `lib/utils/beta_feedback_aggregator.dart`), feedback triage & P0/P1 fixes (`AIO-272`), final `RELEASE_NOTES.md` and `CHANGELOG.md` (`AIO-273`), and `v1.0.0` changelog/tag (`AIO-274`).

### Fixed
- **AIO-38 (`PR #215`)**: Migrated retired Gemini 2.0/2.5 fallback models to active Gemini 3.x Flash-Lite/Flash models with `MINIMAL` thinking config, `{ thought: true }` filtering, and dynamic `/v1beta/models` 404 discovery.
- Default account selection improvements (`17b9843`) and dark-mode contrast audit (`36b5878`).
- Restored missing `lib/widgets/global_feedback.dart` and `lib/utils/error_mapper.dart` removed during Sprint 3 revert (`AIO-272`).
- Fixed `ProviderNotFoundException<ProfileProvider>` and missing `Material` ancestor inside `ProfileScreen` (`AIO-272`).
- Fixed `npm run check:parity` `EISDIR` crash on subdirectories and JS edge-case test failures in `web/savings_goal.js` and `test/currency_formatter.test.js` (`AIO-272`).
- Aligned `database/schema.sql` `delete_user_account()` RPC to explicitly purge `public.savings_goals` (`AIO-243`).

---

## [0.9.0] — 2026-12-23 (Sprint 3)
- Dark/Light mode audit and theme toggle synchronization (`AIO-291`).
- Split Bills flow for receipt scanning and recent transaction shortcuts (`AIO-294`, `AIO-295`).
- Multilingual Ask FinWise Gemini conversational AI (`/api/ai-chat`, `AIO-292`) and Gemini Flash-Lite fallback chain (`AIO-293`, `AIO-38`).
- Default Cash account selection (`AIO-296`), Pre-Spend Decision Radar (`AIO-290`), Design System docs (`AIO-150`), and Simulator Flow / Beta Testing blueprint (`AIO-42`).
- Extensive unit, widget, integration, security, and compatibility QA testing (including `AIO-49`, `AIO-50`).

---

## [0.5.0] — 2026-12-10 (Sprint 2)
- Gemini Vision AI receipt scanner UI and serverless proxy (`AIO-38`, `AIO-39`, `AIO-104`, `AIO-113`–`AIO-119`).
- Savings Goals CRUD, deposit flow, and status filters (`AIO-109`–`AIO-112`).
- Cash-flow forecast chart, 14-day AI purchase insights, and What-If subscription sandbox (`AIO-120`–`AIO-125`).
- Transaction search, month/category filters, edit/delete flows, and CSV/JSON export (`AIO-97`–`AIO-105`, `AIO-129`–`AIO-130`).
- Email/password & Google OAuth authentication (`AIO-88`, `AIO-89`), database account persistence (`AIO-287`, `AIO-288`), offline local fallback (`AIO-134`), and web summary portal (`AIO-147`).

---

## [0.1.0] — 2026-11-26 (Sprint 1)
- Initial Flutter architecture, Material 3 theme, routing, and global state (`AIO-28`, `AIO-63`, `AIO-67`), Dashboard UI (`AIO-34`, `AIO-85`), branding assets (`AIO-60`), input styles (`AIO-66`), login screen (`AIO-70`), transaction model (`AIO-77`), and database indexes (`AIO-82`).
- Google OAuth 2.0, Email/Password auth, password recovery, and local demo mode (`AIO-29`, `AIO-84`, `AIO-88`–`AIO-92`).
- Supabase PostgreSQL schema, Row Level Security (RLS), and CIA Triad hardening (`AIO-30`, `AIO-31`, `AIO-136`, `AIO-137`).
