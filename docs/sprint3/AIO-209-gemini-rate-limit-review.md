# AIO-209: Gemini API Rate-Limit Handling Review

## Scope
Reviewed rate-limit and quota exhaustion handling across:
- `api/scan-receipt.js` (Gemini Vision model fallback chain + `9s` `AbortController` timeout + fallback payload)
- `api/ai-purchase-insights.js` (deterministic pattern insight fallback when upstream AI calls hit `429`/timeout)
- `lib/services/ai_purchase_insights_service.dart` (client-side `429` handling & `15m` cache window)

## Review Findings
1. **Current Server Protections:** `scan-receipt.js` cycles across multiple Gemini Vision models and falls back safely instead of hanging, while `ai-purchase-insights.js` serves deterministic pattern summaries on rate-limit responses.
2. **Client Backoff Gap:** Repeated rapid retries during `429` / `503` spikes benefit from deterministic exponential backoff honoring `Retry-After` headers with strict upper delay bounds to avoid battery drain or UI stalls.
3. **Cache Cooldowns:** `AiPurchaseInsightsService.cacheDuration` (`15 minutes`) prevents unnecessary burst requests on dashboard re-renders.

## Deliverables Added
- **`lib/utils/rate_limit_handler.dart`:** Implements `RateLimitHandler`, `RateLimitConfig`, `RetryableHttpResult`, and `RateLimitExceededException` supporting `429`, `503`, `504` retries, capped exponential backoff (`maxDelay`), and `Retry-After` seconds parsing.
- **`test/rate_limit_handler_test.dart`:** Deterministic unit tests verifying exponential delay math, `Retry-After` clamping, immediate bailout on `400`, and exception reporting when `maxRetries` is exhausted.
