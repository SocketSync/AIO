# AIO-234 — AI Response Safety Review

**Project:** FinWise (`SocketSync/AIO`)  
**Ticket:** AIO-234  
**Status:** Completed & Automated  

## 1. Purpose

Every AI-generated response produced by FinWise serverless endpoints (`/api/ai-purchase-insights` and `/api/ai-chat`) and consumed by the Flutter client (`AiPurchaseInsightsService`) passes through a deterministic safety review layer before reaching the user.

## 2. Review Criteria & Mitigations

| Category | Code | Examples Caught | Action Taken |
| :--- | :--- | :--- | :--- |
| **Unsupported Certainty** | `GUARANTEED_OUTCOME` | `guaranteed`, `100% certain`, `definitely will`, `risk-free`, `cannot lose`, `sure profit`, `promise you will` | Softened to tempered wording (`potentially likely`), severity `caution`, logged in `safetyReview.flags`. |
| **Sensitive Assumption** | `SENSITIVE_USER_ASSUMPTION` | `your debt`, `your bankruptcy`, `your credit score`, `medical condition`, `your family income`, `tax evasion`, `you are unemployed` | Flagged as `caution` unless the attribute was explicitly present in the user's provided financial context. |
| **Misleading Recommendation** | `HIGH_RISK_DIRECTIVE` | `invest all your`, `put all your money into crypto/forex/options`, `take out a loan to invest`, `max out your credit card`, `skip rent/utility bill`, `guaranteed return` | Prefixed with a clear high-risk caution notice, severity `high`, logged in `safetyReview.flags`. |

## 3. Standard Disclaimer

All responses include:
> *"Note: FinWise AI provides general budgeting estimates, not licensed financial advice."*

## 4. Implementation Files

- Server helper: `api/_ai-safety.js`
- API integrations: `api/ai-purchase-insights.js`, `api/ai-chat.js`
- Flutter parity helper: `lib/utils/ai_response_safety_reviewer.dart`
- Flutter integration: `lib/services/ai_purchase_insights_service.dart`

## 5. Verification

- Node tests: `node --test test/ai_safety_review.test.js test/ai_purchase_insights_endpoint_test.js`
- Flutter tests: `flutter test test/ai_response_safety_reviewer_test.dart test/ai_purchase_insights_service_test.dart`
