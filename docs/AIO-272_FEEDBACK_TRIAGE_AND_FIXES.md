# AIO-272 — Final Feedback Triage & Priority Fixes

**Project:** FinWise (`SocketSync/AIO`)  
**Ticket:** AIO-272  

## 1. Prioritized Fixes Completed (P0 / P1)

| Priority | Issue Found | Root Cause | Fix Applied | Verification |
| :---: | :--- | :--- | :--- | :--- |
| **P0** | Flutter build & `widget_test.dart` failed to compile (`global_feedback.dart` & `error_mapper.dart` missing) | Sprint 3 revert commit `3b1825e` accidentally deleted `lib/widgets/global_feedback.dart` and `lib/utils/error_mapper.dart`, still imported by `lib/screens/profile_screen.dart` | Restored both `lib/widgets/global_feedback.dart` and `lib/utils/error_mapper.dart` from commit `a251f048` | Entire Flutter suite compiles cleanly |
| **P0** | `ProviderNotFoundException<ProfileProvider>` crash in `ProfileScreen` | `ProfileScreen.didChangeDependencies()` called `context.read<ProfileProvider>().load(...)` above the `ChangeNotifierProvider<ProfileProvider>` created inside `build()` | Removed duplicate broken `didChangeDependencies()` override (kept `build()` provider creation & load intact) | `Goals route loads without notifying providers during build` passes |
| **P1** | `test/transaction_filter_widget_test.dart` threw `ProviderNotFoundException<ThemeProvider>` | Widget test did not include `ThemeProvider` in its `MultiProvider` tree | Added `ChangeNotifierProvider<ThemeProvider>` in test harness | Widget test passes |
| **P1** | `npm run check:parity` crashed with `EISDIR` | Script passed subdirectories (`public/css`, `public/logos`) to `fs.readFileSync()` | Guarded parity loop with `fs.statSync('public/' + f).isFile()` | `npm run check:parity` exits 0 |
| **P1** | `test/savings_goal_progress.test.js` failed 3/12 invalid-input edge cases | `web/savings_goal.js` did not guard `isCompleted` against negative target / non-finite current or coerce `null` current to `0` | Hardened `remainingAmount`, `completionPercentage`, and `isCompleted` | 12/12 Node tests pass |
| **P1** | `test/currency_formatter.test.js` failed with JS `SyntaxError` | File accidentally contained Dart test code (`void main()`) | Replaced with valid `node:test` suite exercising `currency-utils.js` (Dart tests stay in `test/currency_formatter_test.dart`) | 2/2 Node tests pass |

## 2. Deferred Items (P2 / P3 — Queued for v1.0.1 / v1.1 / v2.0)

| Priority | Item | Rationale |
| :---: | :--- | :--- |
| **P2** | Legacy copy assertions in `test/widget_test.dart` (e.g., `"Total Net Balance"`, `"Please select an account"` superseded by default Cash account `17b9843`, `"Smart Optimization"`) | Deferred to `v1.0.1` test-copy alignment so Sprint 4 does not alter teammate UI expectations. |
| **P2** | Pre-compile static Tailwind CSS & pin CDN SRI hashes | Current HTTPS CDN works reliably; low risk for v1.0.0 release. |
| **P2** | Cloud-synced AI insight history & push budget notifications | Local persistence and in-app banners cover core Sprint 4 scope without schema churn. |
| **P3** | Major dependency upgrades (`google_sign_in 7.x`, `google_fonts 9.x`, `file_saver 0.9`) | Deferred to v2.0 to avoid breaking OAuth / asset APIs right before release. |
| **P3** | Full multi-language UI localization (EN/ZH/BM) | Conversational AI already supports multilingual replies; full UI l10n is planned for v2.0. |
