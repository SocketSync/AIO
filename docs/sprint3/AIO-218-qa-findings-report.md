# AIO-218: Sprint 3 QA Findings & Resolution Report

## Summary
During Sprint 3 QA validation against the integrated `main` branch, four widget/integration test regressions were identified in the Flutter test suite caused by Sprint 3 accessibility label updates and default headless viewport constraints.

## Findings Resolved

| ID | File | Symptom | Root Cause | Fix Applied | Status |
|---|---|---|---|---|---|
| QA-01 | `test/integration_login_logout_test.dart` | `tester.tap(find.text('Explore the demo'))` missed target hit-test (`Offset(409.0, 600.0)` outside `800x600`) | Default Flutter test surface height (`600px`) clipped lower secondary action button on `LoginScreen` | Configured `tester.view.physicalSize = const Size(1280, 1400)` with `addTearDown` reset and added `await tester.ensureVisible(...)` before tapping | Resolved |
| QA-02 | `test/widget_test.dart` | Duplicate match error on `find.text('Goal Name')` and `find.text('Target Amount (RM)')` | Sprint 3 form accessibility labels rendered both field label and `InputDecoration` label text matching `'Goal Name'` / `'Target Amount (RM)'` | Updated assertions to `findsAtLeastNWidgets(1)` to verify presence without brittle exact-count coupling | Resolved |
| QA-03 | `test/widget_test.dart` | Duplicate match error on `find.text('Note')` and `find.text('Description')` in transaction form smoke test | Transaction form field labels and accessibility/decoration labels both exposed `'Note'` and `'Description'` | Updated assertions to `findsAtLeastNWidgets(1)` | Resolved |
| QA-04 | `test/widget_test.dart` | `tester.getTopLeft(find.text('Note'))` and `find.text('Description')` threw `Bad state: Too many elements` | Relative vertical ordering check expected single `'Note'` and `'Description'` text nodes | Scoped finders to `.first` for deterministic layout coordinate measurement | Resolved |

## Verification
- Static analysis: `flutter analyze --no-pub` — 0 issues.
- Full suite: `flutter test --no-pub` — all unit, widget, and integration flow tests passing.
