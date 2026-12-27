# Changelog

All notable changes to **FinWise (`SocketSync/AIO`)** are documented in this file.

## [1.0.0] — 2026-12-27 (Sprint 4 Final Release)
### Added
- **AIO-55:** End-to-end security & API QA report and automated `node:test` suite (`test/e2e_security_api_qa_test.js`).
- **AIO-221:** Monthly spending trend aggregator & Material 3 bar chart card (`lib/widgets/spending_trend_chart.dart`).
- **AIO-224:** Unusual spending spike, duplicate charge, and large expense detector (`lib/services/unusual_spending_detector.dart`).
- **AIO-227:** Savings scenario comparison calculator & card (`lib/widgets/savings_scenario_comparison_card.dart`).
- **AIO-231:** AI action recommendation engine & interactive list (`lib/services/ai_action_recommendation_engine.dart`, `lib/widgets/ai_action_recommendations_list.dart`).
- **AIO-235:** Multi-format CSV (formula-safe), JSON, and Markdown exporter (`lib/services/financial_data_exporter.dart`).
- **AIO-236:** Dependency-free `%PDF-1.4` monthly financial report generator (`lib/services/pdf_monthly_report_generator.dart`).
- **AIO-242:** Multi-step enhanced account deletion dialog (`lib/widgets/profile/enhanced_account_deletion_dialog.dart`).
- **AIO-247:** Web XSS sanitizer utility (`api/lib/xss-sanitizer.js`), audit report, and unit tests.
- **AIO-249:** Sliding-window API abuse guard (`api/lib/abuse-guard.js`), audit report, and unit tests.
- **AIO-254:** Master 1024×1024 SVG app icon, cross-platform manifest, and `FinWiseAppIconBadge` widget.
- **AIO-255:** Vector splash screen graphic and adaptive light/dark `FinWiseSplashView` widget.
- **AIO-262:** Post-deployment smoke check runner (`scripts/post_deploy_smoke_check.js`), report, and tests.
- **AIO-265:** End-user guide (`docs/USER_GUIDE.md`) and quick-start FAQ (`docs/QUICK_START_FAQ.md`).
- **AIO-269:** 14-slide presentation deck, demo script, timing breakdown, and Q&A speaker notes.
- **AIO-271:** Beta testing feedback report & SUS metric aggregator (`lib/utils/beta_feedback_aggregator.dart`).
- **AIO-273:** Final `RELEASE_NOTES.md` and `CHANGELOG.md`.

### Fixed
- **AIO-38 (`PR #215`):** Migrated retired Gemini 2.0/2.5 fallback models to active Gemini 3.x Flash-Lite/Flash models with `MINIMAL` thinking config, `{ thought: true }` filtering, and dynamic `/v1beta/models` 404 discovery.
- Default account selection improvements (`17b9843`) and dark-mode contrast audit (`36b5878`).

## [0.3.0] — Sprint 3
### Added
- 14-day AI purchase insights backend & aggregator (`AIO-50`), simulator sandbox (`AIO-49`), AI insights loading/error/empty/readability/feedback UI, API error & rate-limit resilience, request redaction, env config & RLS audits, and QA widget fixes.

## [0.2.0] — Sprint 2
### Added
- Gemini Vision receipt scanning backend & line-item parsing (`AIO-38`, `AIO-104`, `AIO-115`–`AIO-117`), email/password & Google OAuth authentication (`AIO-88`, `AIO-89`), month filters (`AIO-100`), transaction edit flow (`AIO-102`), database account persistence (`AIO-287`, `AIO-288`), offline local fallback (`AIO-134`), and web summary portal (`AIO-147`).

## [0.1.0] — Sprint 1
### Added
- Initial Flutter architecture & global state (`AIO-28`), Dashboard UI (`AIO-34`, `AIO-85`), branding assets (`AIO-60`), input styles (`AIO-66`), login screen (`AIO-70`), transaction model (`AIO-77`), and database indexes (`AIO-82`).
