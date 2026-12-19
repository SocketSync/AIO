# AIO-208: API Error Response Consistency Review & Standardization

## Scope
Audited all serverless endpoints under `api/` (`accounts.js`, `ai-purchase-insights.js`, `config.js`, `login.js`, `scan-receipt.js`, `transactions.js`, `version.js`) alongside Flutter HTTP client error handling (`AiPurchaseInsightsService`, `DatabaseService`, `AuthService`).

## Audit Findings
1. **Standardized JSON Envelope:** Most endpoints return `{ success: false, message: "..." }`, while some legacy branches included `{ error: "..." }` or omitted machine-readable `code` and `retryable` flags.
2. **HTTP Status Alignment:**
   - `400 Bad Request` / `413 Payload Too Large`: User-correctable input/payload errors (`retryable: false`).
   - `401 Unauthorized` / `403 Forbidden`: Safe auth messages without disclosing token validation internals.
   - `405 Method Not Allowed`: Consistent guard on non-`POST`/`GET` handlers.
   - `429 Too Many Requests` & `5xx`: Marked `retryable: true` with optional `Retry-After` propagation.
3. **Client Transport Normalization:** Network failures (`TimeoutException`, `SocketException`) and non-JSON proxy HTML error pages (`FormatException`) require graceful mapping before reaching UI snackbars.

## Implemented Improvements
- **`api/lib/error-response.js`:** Shared CommonJS helper (`buildErrorEnvelope`, `sendApiError`) enforcing `{ success: false, code, message, retryable }` and setting `Retry-After` headers when applicable.
- **`lib/utils/api_error_handler.dart`:** Standardized Dart mapper (`ApiErrorHandler.fromResponse` and `ApiErrorHandler.fromException`) converting HTTP status codes, JSON envelopes (`message` or `error`), and transport exceptions into predictable `ApiErrorResponse` models.
- **`test/api_error_handler_test.dart`:** Unit test coverage verifying 400/401/403/405/413/429/503 mapping and exception normalization.
