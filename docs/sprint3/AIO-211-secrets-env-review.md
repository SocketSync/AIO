# AIO-211: Secrets & Environment Configuration Review

## Scope
Audited client-side Dart configuration (`SupabaseService`, `AiPurchaseInsightsService`, `pubspec.yaml`), `.gitignore` exclusion rules, and Vercel serverless environment variable usage across `api/`.

## Security Checklist
| Control | Status | Verification Notes |
| :--- | :--- | :--- |
| `.env` files ignored in Git | Pass | Local `.env` / credential files are excluded from tracked commits; only template placeholders belong in `.env.example`. |
| Server-only Gemini key isolation | Pass | `GEMINI_API_KEY` is read exclusively in serverless functions (`api/scan-receipt.js`, `api/ai-purchase-insights.js`), never bundled in Flutter `--dart-define` defaults. |
| Supabase `anon` vs `service_role` split | Pass | Client bundles use only `SUPABASE_URL` and `SUPABASE_ANON_KEY`; privileged keys stay strictly in server/Vercel project settings. |
| Production transport protocol | Pass | `SUPABASE_URL` and remote `APP_URL` endpoints require `https://` in production builds. |
| Safe diagnostics masking | Pass | Implemented `EnvConfigValidator.maskValue` and `safeSummary` so logs never print unredacted tokens. |

## Deliverables Added
- **`lib/utils/env_config_validator.dart`:** Programmatic validation for client-safe env keys, HTTPS enforcement, template placeholder detection, and secret leak checks (`SUPABASE_SERVICE_ROLE_KEY`, `GEMINI_API_KEY`, `AIza...`).
- **`test/env_config_validator_test.dart`:** Unit tests validating pass/fail rules and key masking without embedding real credentials.
