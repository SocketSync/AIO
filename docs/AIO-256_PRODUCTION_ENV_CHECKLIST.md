# AIO-256 — Production Environment Variables Checklist

**Project:** FinWise (`SocketSync/AIO`)  
**Ticket:** AIO-256  

## 1. Vercel Production Environment Variables

Configure under **Vercel Project → Settings → Environment Variables → Production**:

| Variable | Visibility | Required | Notes |
| :--- | :--- | :--- | :--- |
| `APP_URL` | Public / Server | Yes | `https://www.finwise-app.xyz` |
| `FINWISE_PUBLIC_URL` | Public / Server | Yes | `https://www.finwise-app.xyz` |
| `SUPABASE_URL` | Public / Server | Yes | Supabase project HTTPS URL |
| `SUPABASE_ANON_KEY` | Public / Server | Yes | Public `anon` key only (RLS enforced) |
| `GEMINI_API_KEY` | **Server-only** | Yes | Used by `/api/scan-receipt`, `/api/ai-purchase-insights`, `/api/ai-chat` |
| `OPENAI_API_KEY` | **Server-only** | Optional | Failover provider for receipt OCR & AI chat |
| `CRON_SECRET` | **Server-only** | Optional | Protects scheduled cleanup endpoints |
| `SUPABASE_SERVICE_ROLE_KEY` | **Server-only** | Optional | **Never** expose to client HTML/JS or Flutter `--dart-define` |

## 2. Flutter Production Build Flags (`--dart-define`)

```bash
flutter build apk --release \
  --dart-define=APP_URL=https://www.finwise-app.xyz \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-public-anon-key
```

> Do **NOT** pass `GEMINI_API_KEY`, `OPENAI_API_KEY`, or `SUPABASE_SERVICE_ROLE_KEY` via `--dart-define`.

## 3. Secret Rotation & Hygiene
1. Keep real `.env` files strictly local and ignored by `.gitignore`.
2. Rotate `GEMINI_API_KEY` quarterly or immediately if exposed in logs/commits.
3. Run `node scripts/verify_env.js` before every release (and `node scripts/verify_env.js --check-runtime` in CI/CD without printing secret values).
