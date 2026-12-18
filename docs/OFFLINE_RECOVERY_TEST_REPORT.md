# Offline-to-Online Recovery Test Report (AIO-213)

**Test Suite**: `test/offline_to_online_recovery_test.dart`  
**Status**: Passed (3/3 test cases)

## Scenarios Verified
1. **Offline CRUD & Local Fallback (`DatabaseService` + `TransactionProvider`)**:
   - Verified `fetchTransactions` loads partitioned local records when Supabase is unconfigured/offline.
   - Verified creating transactions offline updates state immediately without crashing and `clear()` scrubs state on sign-out.
2. **Offline Failure to Live AI Recovery (`AiPurchaseInsightsService` + `AiPurchaseInsightCard`)**:
   - Simulated offline network failure (`http.ClientException`) via `MockClient`.
   - Verified `AiPurchaseInsightCard` surfaces a user-friendly connectivity message alongside the local pattern-based fallback insight.
   - Restored connectivity (`200 OK`) and re-triggered generation; verified live insight renders, offline error clears, and button transitions to `Refresh insight`.
3. **Cross-Session Error & Cache Scrubbing**:
   - Verified `TransactionProvider.clear()` resets pending offline errors, cached insights, and transaction lists when signing out.
