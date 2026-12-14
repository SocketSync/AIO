# 🖥️ FinWise Backend — Deployment & Configuration Guide

This guide documents how to deploy and configure the **FinWise** backend services (Supabase Cloud PostgreSQL + optional PHP/Python local sync server).

---

## 🗄️ 1. Supabase Cloud Database Setup (Primary Production Backend)

1. Open the **Supabase SQL Editor** for your project.
2. Execute `database/schema.sql` to create `public.profiles`, `public.categories`, and `public.transactions`.
3. Execute `database/security_hardening_cia.sql` to enforce Row Level Security (`auth.uid() = user_id`), database `CHECK` constraints, and seed the clean demo user (`demo@finwise-app.xyz`).

---

## ⚙️ 2. Environment Variable Configuration (`.env`)

All sensitive and environment-specific settings are managed via `.env` (which is strictly ignored by Git via `.gitignore`):

```env
APP_URL=https://www.finwise-app.xyz
FINWISE_PUBLIC_URL=https://www.finwise-app.xyz
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-public-anon-key
```

### Optional PHP MySQL & SMTP Environment Variables
`backend/config/database.php` and `backend/config/smtp.php` read credentials exclusively from environment variables (`DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASS`, `SMTP_HOST`, `SMTP_USER`, `SMTP_PASS`) and never hardcode secrets in source code.

---

## 🚀 3. Starting the Development Server

- **Python Real-Time Sync Server**:
  ```bash
  python server.py 3000 public
  ```
- **PHP Backend Server**:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\backend\start-dev-server.ps1
  ```

---

## ☁️ 4. Vercel Serverless Deployment (AIO-143)

Production serverless functions live under `api/` and are routed via `vercel.json`:

| Endpoint | Method | Purpose | Timeout (`maxDuration`) |
| :--- | :--- | :--- | :--- |
| `/api/config` | `GET` | Public Supabase URL, Anon Key, and canonical `APP_URL` | Default (10s) |
| `/api/accounts` | `GET` | Sanitized public demo account metadata | Default (10s) |
| `/api/login` | `POST` | Demo credential verification (SHA-256) | Default (10s) |
| `/api/transactions` | `GET` | Default demo seed transactions | Default (10s) |
| `/api/transactions/version` | `GET` | Rewritten to `/api/version` for ledger version polling | Default (10s) |
| `/api/scan-receipt` | `POST` | Gemini Vision / OpenAI receipt extraction proxy | `30s` |
| `/api/ai-purchase-insights` | `POST` | 14-day duplicate purchase insights engine | `30s` |

### Required Vercel Environment Variables
Configure in **Vercel Project Settings -> Environment Variables**:
- `SUPABASE_URL`, `SUPABASE_ANON_KEY`
- `GEMINI_API_KEY` (and optional `OPENAI_API_KEY` failover)
- `APP_URL=https://finwise-app.xyz`
- `CRON_SECRET` & `SUPABASE_SERVICE_ROLE_KEY` (if scheduled cleanup cron is enabled)

### Static Parity Rule (`public/` vs Root)
Vercel serves static assets from `public/`, while Netlify (`netlify.toml`) serves from `.`. Always mirror edits to root `.html`/`.js` files into `public/` and run `npm run check:parity` & `npm run check:api` before pushing.
