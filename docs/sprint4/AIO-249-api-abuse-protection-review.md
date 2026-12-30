# AIO-249: API Abuse Protection Review Report

## 1. Scope
Reviewed all FinWise Vercel serverless endpoints under `api/` for DoS resilience, AI cost/quota abuse controls, payload ceilings, upstream timeouts, and deduplication caching.

## 2. Current Controls Across `/api/*`

| Endpoint | Payload / Size Bound | Timeout Budget | Caching / Deduplication | Upstream Quota Guard |
|---|---|---|---|---|
| `POST /api/scan-receipt` | 10MB max base64 (`413`), strict MIME whitelist (`400`) | 24s total deadline, <=9s per Gemini/OpenAI call | SHA-256 response cache (10 min TTL, max 50 entries) + 30 min model discovery cache | `429`/`403` surfaced cleanly; fallback chain prevents runaway loops |
| `POST /api/ai-chat` | Max 14 turns, 2,000 chars/turn | 24s total deadline, <=8s per call | N/A (stateful conversation) | Breaks immediately on `401`/`403`; single transient `503` retry |
| `POST /api/ai-purchase-insights` | Compact summary fields only | 7s per upstream call | In-memory insight cache | Skips LLM when <3 non-itemized records |
| `GET /api/config`, `GET /api/version` | Read-only static/env responses | Instant | Cache-friendly | Rejects non-GET verbs (`405`) |

## 3. Hardening Delivered (`api/lib/abuse-guard.js`)
- **`extractClientIp(req)`**: Extracts the leading client IP from `x-forwarded-for`, falling back to `x-real-ip` and `req.socket.remoteAddress`.
- **`enforcePayloadSizeLimit(payload, maxBytes)`**: Rejects oversized JSON/string request bodies with HTTP `413` before upstream AI calls.
- **`createSlidingWindowLimiter({ maxRequests, windowMs, maxClients, now })`**: Bounded-memory per-IP sliding-window rate limiter returning `{ allowed: false, status: 429, retryAfterSeconds }` during burst abuse and resetting automatically after `windowMs`.

## 4. Verification & Next-Step Deployment Note
- Automated Node suite: `test/api_abuse_protection_test.js` covers burst throttling, `retryAfterSeconds`, sliding-window recovery, bounded client map eviction, proxy IP extraction, and `413` payload ceiling enforcement.
- Because Vercel serverless instances are stateless across regions, pair `api/lib/abuse-guard.js` with Upstash Redis or Vercel Firewall rules for global cross-instance rate enforcement in high-traffic production.
