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
- **Analytics & Planning**: Category spending trends (`AIO-222`), budget threshold notifications UI & configurable warning chips (`AIO-225`), and savings goal completion-date forecasting (`AIO-226`).
- **AI Governance & History**: Local AI insight history panel (`AIO-232`) and deterministic AI response safety review filter across API and Flutter (`AIO-234`).
- **Legal, Security & Ops**: Terms of Use screen & web page (`AIO-241`), end-to-end account deletion verification with `savings_goals` purge (`AIO-243`), dependency vulnerability review (`AIO-246`), hardened API input validation across all 8 endpoints (`AIO-248`), production environment checklist & leak scanner (`AIO-256`), and ordered clean-environment DB migration verifier (`AIO-257`).
- **Final Documentation & Release**: Final system architecture diagrams (`AIO-264`), 5-minute end-to-end demo recording script (`AIO-54`), updated release `README.md` (`AIO-263`), known limitations & roadmap (`AIO-270`), feedback triage & P0/P1 fixes (`AIO-272`), and `v1.0.0` changelog/tag (`AIO-274`).

### Fixed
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
- Extensive unit, widget, integration, security, and compatibility QA testing.

---

## [0.5.0] — 2026-12-10 (Sprint 2)
- Gemini Vision AI receipt scanner UI and serverless proxy (`AIO-38`, `AIO-39`, `AIO-113`–`AIO-119`).
- Savings Goals CRUD, deposit flow, and status filters (`AIO-109`–`AIO-112`).
- Cash-flow forecast chart, 14-day AI purchase insights, and What-If subscription sandbox (`AIO-120`–`AIO-125`).
- Transaction search, month/category filters, edit/delete flows, and CSV/JSON export (`AIO-97`–`AIO-105`, `AIO-129`–`AIO-130`).

---

## [0.1.0] — 2026-11-26 (Sprint 1)
- Initial Flutter architecture, Material 3 theme, routing, and global state (`AIO-28`, `AIO-63`, `AIO-67`).
- Google OAuth 2.0, Email/Password auth, password recovery, and local demo mode (`AIO-29`, `AIO-84`, `AIO-88`–`AIO-92`).
- Supabase PostgreSQL schema, Row Level Security (RLS), and CIA Triad hardening (`AIO-30`, `AIO-31`, `AIO-136`, `AIO-137`).
