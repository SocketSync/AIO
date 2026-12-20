# Slow Network Scenarios Test Report (AIO-214)

**Test Suites**: `test/slow_network_scenarios_test.dart`, `test/scan_receipt_slow_network.test.js`  
**Status**: Passed (4 Flutter test cases + 2 Node API test cases)

## Scenarios Verified
1. **Request Timeout Handling (`AiPurchaseInsightsService`)**:
   - Verified requests exceeding `requestTimeout` abort cleanly and throw `AiPurchaseInsightsException` with a clear retry message.
2. **In-Flight Deduplication & Stale Epoch Guard (`TransactionProvider`)**:
   - Verified overlapping insight requests share one HTTP flight without duplicating network traffic.
   - Verified slow responses arriving after `clear()` (sign-out) are safely discarded.
3. **Loading State UX (`AiPurchaseInsightCard`)**:
   - Verified spinner and loading copy appear while slow responses are pending and clear automatically upon resolution.
4. **Scanner Cancellation During Slow Processing (`ReceiptScannerScreen`)**:
   - Verified tapping `Cancel Scan` increments `_scanEpoch` and prevents delayed timers from jumping back into preview state.
5. **Serverless Receipt Timeout & Failover (`api/scan-receipt.js`)**:
   - Verified aborted Gemini Vision calls fail over to OpenAI Vision and, if all providers time out, return structured `allModelsFailed: true` responses without unhandled rejections.
