# AIO-248 — API Input Validation Review

**Project:** FinWise (`SocketSync/AIO`)  
**Ticket:** AIO-248  

## 1. Shared Validation Helper
Created `api/_validation.js` providing:
- `enforceMethod(req, res, allowedMethods)` — CORS preflight handling & strict `405 METHOD_NOT_ALLOWED` JSON responses.
- `isPlainObject(value)` — rejects arrays, primitives, and `null` where JSON objects are required.
- `enforceBodySize(body, maxBytes)` — returns `413 PAYLOAD_TOO_LARGE` when serialized payload exceeds route limit.
- `validateNonEmptyString(value, field, { maxLen, pattern })` — required string, length, and format checks.
- `validateArrayField(value, field, { maxItems, required })` — array type, emptiness, and upper-bound checks.

## 2. Endpoint Validation Matrix

| Endpoint | Methods | Max Body Size | Key Input Checks |
| :--- | :--- | :--- | :--- |
| `/api/login` | `POST`, `OPTIONS` | 4 KB | Plain object, valid `email` regex (≤254), non-empty `passwordHash` (≤128). |
| `/api/ai-purchase-insights` | `POST`, `OPTIONS` | 256 KB | Plain object, `recentTransactions` array (≤200), `currentReceipt` object/null, `currency` string (≤10). |
| `/api/ai-chat` | `POST`, `OPTIONS` | 128 KB | Plain object, required non-empty `messages` array (≤50), `financialContext` plain object. |
| `/api/scan-receipt` | `POST`, `OPTIONS` | 10 MB base64 | Plain object, `imageBase64` string (≤10 MB), allowed MIME types (`jpeg/png/webp/heic/heif/pdf`), `categories` & `accounts` arrays (≤60). |
| `/api/accounts` | `GET`, `OPTIONS` | N/A | Strict method enforcement (`405` on non-GET); `Cache-Control: no-store`. |
| `/api/config` | `GET`, `OPTIONS` | N/A | Strict method enforcement (`405` on non-GET). |
| `/api/transactions` | `GET`, `OPTIONS` | N/A | Strict method enforcement (`405` on non-GET). |
| `/api/version` | `GET`, `OPTIONS` | N/A | Strict method enforcement (`405` on non-GET). |

## 3. Verification
- `npm run check:api` — syntax clean across all `api/*.js`.
- `node --test test/api_input_validation.test.js test/ai_purchase_insights_endpoint_test.js test/scan_receipt_api.test.js`
