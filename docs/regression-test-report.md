# FinWise Full Regression Test Suite Report (`AIO-251`)

**Date:** 2026-12-30  
**Base Commit:** `8310764` (`origin/main`)  
**Branch:** `test/AIO-251-regression-test-suite`

---

## 1. Regression Defects Found & Fixed

| Defect | Root Cause | Fix Applied | Verification |
| :--- | :--- | :--- | :--- |
| **`public/profile.html` out of sync with root `profile.html`** (`50 insertions, 2 deletions`) | Commit `86885d5` (`AIO-239`) updated root `profile.html` with AI Data Privacy sections without mirroring to `public/profile.html` | Synced `profile.html` → `public/profile.html` | `PARITY_MISMATCHES_AFTER_FIX=0` (SHA-256 verified across all files in `public/`) |

---

## 2. New Regression Test Coverage Added
1. **`test/core_flows_regression_test.dart` (Flutter / Dart):**
   - `AuthService.hashPassword` deterministic SHA-256 verification.
   - `TransactionProvider` income/expense/balance aggregation (`totalIncome`, `totalExpense`, `totalBalance`, `allTimeBalance`).
   - Single-record `updateTransaction` isolation verifying sibling accounts remain unmutated.
   - Month scoping (`setMonthFilter`) separating monthly net cash flow from all-time balance.
2. **`test/core_regression_suite.test.js` (Serverless API / Node test runner):**
   - `api/login.js`: malformed email rejection (`400 INVALID_EMAIL`) and valid Demo credential login (`200`).
   - `api/ai-chat.js`: HTTP method guard (`405`), empty `messages` guard (`400`), and graceful `503 AI_NOT_CONFIGURED` handling when keys are unset.

---

## 3. Actual Command Execution Log

### A. Root ↔ `public/` Asset Parity Check (Before & After Fix)
```text
# Before fix:
MISMATCH: profile.html
PARITY_MISMATCHES=1

# After syncing profile.html -> public/profile.html:
PARITY_MISMATCHES_AFTER_FIX=0
```

### B. Serverless API Static Integrity Check (`api/*.js`)
```text
API_CHECK accounts.js braces=5/5
API_CHECK ai-chat.js braces=144/144
API_CHECK ai-purchase-insights.js braces=137/137
API_CHECK config.js braces=3/3
API_CHECK investing-eod.js braces=146/146
API_CHECK login.js braces=17/17
API_CHECK scan-receipt.js braces=215/215
API_CHECK transactions.js braces=21/21
API_CHECK version.js braces=3/3
API_CHECK _validation.js braces=53/53
```

### C. Local Runtime Checks (`dart.exe`, `flutter`, `node`)
```text
# Direct Dart SDK check:
Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64"

# Flutter tool snapshot invocation:
Flutter failed to open a file at "C:\Users\sheng\OneDrive\Documents\Github\flutter\bin\cache\lockfile".
The flutter tool cannot access the file or directory.
Please ensure that the SDK and/or project is installed in a location that has read/write permissions for the current user.

# Node CLI check on local Windows host:
node : The term 'node' is not recognized as the name of a cmdlet, function, script file, or operable program.
```

> **Note:** On this local Windows workstation, the Flutter SDK resides inside a OneDrive-synced folder (`OneDrive\Documents\Github\flutter`) which blocks Flutter's `bin\cache\lockfile`, and `node` is not installed locally. Full `flutter test` (18 Dart test files including `test/core_flows_regression_test.dart`) and `node --test` (10 JS test files including `test/core_regression_suite.test.js`) execute automatically in GitHub Actions / CI on this Pull Request.
