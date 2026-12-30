# 💰 FinWise — AI-Powered Personal Financial Intelligence (v1.0.0)

> **Smart Cross-Platform Financial Management, Itemized Receipt OCR, Multilingual AI Advisor & Real-Time Budget Tracking System**  
> Built with **Flutter**, **Supabase (PostgreSQL + Realtime + Auth)**, **Vercel Serverless Functions**, and **Google Gemini AI** (`https://www.finwise-app.xyz`)

---

## 👥 Project Team & Architecture Roles

| Role | Primary Module |
| :--- | :--- |
| **Project Lead & Backend Architect** | Authentication, CIA Triad Security, RLS & Supabase Cloud Sync |
| **Frontend & Analytics Lead** | Real-Time Expense Tracker, Itemized Ledger, Trends & AI Purchase Insights |
| **AI & Simulation Lead** | Gemini Vision Receipt OCR, Multilingual AI Chat, What-If Simulator & Forecasting |
| **Quality Assurance & UI/UX Lead** | Material 3 Responsive Design, Dark/Light Theme, Savings Goals & E2E Testing |

---

## 📖 Project Overview

**FinWise** is a cross-platform financial literacy, expense tracking, and AI advisory platform engineered for university students (including UTM students) and young professionals. Combining a **Flutter mobile/multi-platform client** and a **production Web Portal** (`https://www.finwise-app.xyz`) with **Google Gemini AI** and **Supabase PostgreSQL**, FinWise delivers proactive financial clarity without manual spreadsheet fatigue.

### ✨ Core Features (Sprints 1–4)
- **Authentication & Demo Protection**: Google OAuth 2.0, Email/Password dual login, password recovery with cooldown timer, and an immutable public demo account (`demo@finwise-app.xyz`).
- **Real-Time Ledger & Itemized Receipts**: Expandable transaction cards backed by PostgreSQL `receipt_items` (`JSONB` + GIN index), account/bank selector (defaulting to Cash), category/month filters, search, pagination, and CSV/JSON export.
- **Gemini Vision Receipt OCR & Split Bills**: Multimodal receipt/invoice/PDF extraction via `/api/scan-receipt` (with model fallback chain, MIME/size guards, and SHA-256 caching) plus TNG-style bill splitting.
- **Budgets, Threshold Alerts & Savings Goal Forecast**: Dynamic monthly budget tracker with configurable approaching/exceeded threshold banners, full Savings Goals CRUD, and interactive weekly/monthly completion-date forecasting.
- **Analytics, Trends & Cash-Flow Forecasting**: 3M/6M cash-flow forecast chart, multi-month category spending trends, and behavioral diagnostics synced with live ledger data.
- **14-Day AI Purchase Insights, History & Safety Review**: Duplicate-purchase pattern detection, local insight history review (up to 20 items), deterministic safety review filter (unsupported certainty, sensitive assumptions, high-risk directives), and explicit non-advisory disclaimers.
- **Multilingual Ask FinWise AI Advisor**: Multi-turn conversational AI (`/api/ai-chat`) supporting English, Chinese, Bahasa Melayu, Korean, German, Thai, and natural code-switching, plus Web voice chat controls.
- **What-If Financial & Subscription Simulator**: Interactive 6-month savings and recurring subscription sandbox.
- **Accessibility, Privacy & Legal**: Full Light/Dark theme synchronization, Terms of Use screen/page (`/terms`), JSON data export, and atomic account deletion RPC (`public.delete_user_account()`).

---

## 🛠️ Tech Stack

| Layer | Technology | Purpose |
| :--- | :--- | :--- |
| **Mobile & Cross-Platform UI** | **Flutter 3.x (Dart `^3.5.0`)**, `provider`, Material 3, Google Fonts (`Inter`) | Android, iOS, Web & Desktop app with reactive `ChangeNotifier` state |
| **Web Portal** | **HTML5, Tailwind CSS, ES6+, WebRTC Camera API, Web Speech API** | Zero-build responsive portal (`public/` mirrored with root HTML/JS) |
| **Backend & Database** | **Supabase (PostgreSQL 15, PostgREST, Realtime)** | Relational storage, `JSONB` line-item indexing, triggers & `SECURITY DEFINER` RPCs |
| **Authentication** | **Supabase Auth + Google OAuth 2.0 (`google_sign_in`)** | Passwordless Google sign-in, email/password auth & session scrubbing |
| **AI & OCR Engine** | **Google Gemini (`3.5 / 3 / 2.5 Flash-Lite`) + OpenAI `gpt-4o-mini` failover** | Multimodal receipt OCR, 14-day insights & multilingual advisor |
| **Hosting & Serverless** | **Vercel Serverless Functions (`Node.js 22.x`, 0 runtime npm deps)** | Server-side API proxy, input validation, caching & safety review |

---

## 🏗️ System Architecture

```mermaid
flowchart TD
    subgraph Clients["Client Applications"]
        Flutter["Flutter App (Android / iOS / Web / Desktop)\nAuthService, TransactionProvider, SavingsGoalProvider,\nProfileProvider, ThemeProvider"]
        WebPortal["Production Web Portal (finwise-app.xyz)\nDashboard, Transactions, Summary, Insights, Profile,\nTerms, Split Bills, Dark/Light Mode & AI Chat FAB"]
    end

    subgraph Serverless["Vercel Serverless API Layer (/api)"]
        ScanAPI["POST /api/scan-receipt\nOCR + MIME/Size Guard + Model Fallback"]
        InsightAPI["POST /api/ai-purchase-insights\n14-Day Pattern Engine + Safety Review"]
        ChatAPI["POST /api/ai-chat\nMultilingual Conversational AI + Safety Review"]
        CoreAPI["GET /api/config, /api/accounts, /api/transactions,\n/api/version • POST /api/login"]
    end

    subgraph AI["AI Provider Chain"]
        Gemini["Google Gemini Flash-Lite Models\n+ OpenAI gpt-4o-mini Failover"]
    end

    subgraph Backend["Supabase Cloud (PostgreSQL 15 + Auth + Realtime)"]
        SupaAuth["Supabase Auth (OAuth 2.0 + Email)"]
        RLS["Row Level Security (RLS) & CHECK Constraints"]
        Tables[("Tables:\n• public.profiles\n• public.categories (12 default)\n• public.transactions (receipt_items JSONB)\n• public.savings_goals")]
    end

    Flutter <-->|Supabase SDK + Realtime| SupaAuth
    WebPortal <-->|Supabase JS v2 + Realtime| SupaAuth
    SupaAuth --> RLS --> Tables
    Flutter -->|HTTPS REST| ScanAPI
    Flutter -->|HTTPS REST| InsightAPI
    WebPortal -->|HTTPS REST| ScanAPI
    WebPortal -->|HTTPS REST| InsightAPI
    WebPortal -->|HTTPS REST| ChatAPI
    WebPortal -->|HTTPS REST| CoreAPI
    ScanAPI --> Gemini
    InsightAPI --> Gemini
    ChatAPI --> Gemini
```

---

## 📂 Repository Directory Structure

```text
FinWise/
├── lib/                                   # Cross-Platform Flutter Application
│   ├── main.dart                          # Entry point, Supabase init, MultiProvider & route guards
│   ├── theme/                             # Material 3 light/dark theme & branding assets
│   ├── models/                            # Transaction, Category, SavingsGoal, Profile & analytics models
│   ├── providers/                         # Transaction, SavingsGoal, Profile & Theme providers
│   ├── services/                          # Auth, Supabase, Database, SavingsGoal, AI Insights & Export
│   ├── utils/                             # Currency formatting & AI response safety helpers
│   ├── screens/                           # Login, Register, Dashboard, Budgets, Insights, Simulator, Profile, Terms
│   └── widgets/                           # Reusable cards, charts, modals, pickers & responsive containers
│
├── api/                                   # Vercel Serverless Functions (Node.js 22.x)
│   ├── scan-receipt.js                    # POST: Gemini Vision OCR proxy with failover & caching
│   ├── ai-purchase-insights.js            # POST: 14-day duplicate pattern detector & insight API
│   ├── ai-chat.js                         # POST: Multilingual conversational AI advisor
│   ├── login.js                           # POST: Demo credential verification
│   ├── config.js                          # GET: Public Supabase anon config & APP_URL
│   ├── accounts.js                        # GET: Sanitized demo account metadata
│   ├── transactions.js                    # GET: Default seeded demo transactions
│   └── version.js                         # GET: Ledger version polling endpoint
│
├── public/ & root HTML/JS                 # Production Web Portal (keep mirrored via SHA-256 parity)
│   ├── login.html, register.html, forgot_password.html, reset_password.html
│   ├── dashboard.html, transactions.html, summary.html, insights.html, profile.html
│   └── theme-manager.js, account-picker.js, category-picker.js, split-bill.js, currency-utils.js
│
├── database/                              # Ordered Supabase PostgreSQL Migrations & Verification
│   ├── schema.sql                         # Core tables, triggers, demo protection & delete RPC
│   ├── add_receipt_items_column.sql       # JSONB line items & GIN index
│   ├── add_account_columns.sql            # Account type & name columns
│   ├── savings_goals_migration.sql        # Savings goals table & RLS
│   ├── profile_customization_migration.sql# Extended profile & preference fields
│   ├── add_performance_indexes.sql        # Query performance indexes
│   ├── security_hardening_cia.sql         # Strict RLS policies & CHECK constraints
│   ├── fix_transactions_and_seed_demo.sql # Seeded demo account & transactions
│   ├── verify_rls_policies.sql            # RLS policy audit script
│   └── SUPABASE_SETUP.md                  # Supabase cloud setup guide
│
├── docs/                                  # Architecture, Design, Deployment & QA Reports
│   ├── DESIGN_SYSTEM.md                   # UI tokens, spacing, typography & dark/light specs
│   ├── TESTING_REPORT.md                  # CIA Triad security, auth & CRUD test report
│   ├── BACKEND_DEPLOYMENT.md              # Vercel serverless & static parity guide
│   ├── ANDROID_SETUP_GUIDE.md             # Android build & OAuth configuration guide
│   └── AIO-42_DESIGN_AND_BETA_REPORT.md   # Simulator flow spec & UTM beta testing form
│
└── test/                                  # Automated Flutter & Node Test Suites
    ├── *.dart                             # Unit & widget tests across models, services & screens
    └── *.js                               # Node built-in test runner checks for API & web logic
```

---

## 🔒 Security Architecture (CIA Triad Hardened)
1. **Confidentiality**: Owner-only RLS (`auth.uid() = user_id` / `auth.uid() = id`) across all user tables; private keys (`GEMINI_API_KEY`, `OPENAI_API_KEY`, `SUPABASE_SERVICE_ROLE_KEY`) live exclusively on the server; `.gitignore` blocks `.env*` and `accounts.json`.
2. **Integrity**: PostgreSQL `CHECK` constraints (`amount > 0`, valid enum types, non-empty titles), demo profile immutability trigger (`trg_protect_demo_profile`), XSS sanitization (`escapeHtml()`), and API input validation.
3. **Availability**: Timeouts across Supabase & AI requests, multi-model Gemini fallback chain + OpenAI failover, deterministic fallback insights, and graceful offline local caching.

---

## 🚀 Setup, Run, Test & Deployment

### Prerequisites
- **Flutter SDK** `>= 3.2.0` (Dart `^3.5.0`)
- **Node.js** `>= 22.x` (for Vercel serverless API checks and Node tests)
- **Python 3.x** (optional local web portal server `server.py`)
- **Supabase Project** & **Google Gemini API Key**

### 1. Clone & Configure Environment
```bash
git clone https://github.com/SocketSync/AIO.git
cd AIO
cp .env.example .env
```
Fill in `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `APP_URL`, and server-only `GEMINI_API_KEY` (never commit `.env`).

### 2. Initialize Supabase Database
Execute the SQL migration scripts in `database/` in the order documented in [database/SUPABASE_SETUP.md](database/SUPABASE_SETUP.md).

### 3. Run the Flutter Application
```bash
flutter pub get

# Connected to live Supabase backend:
flutter run -d chrome \
  --dart-define=APP_URL=https://www.finwise-app.xyz \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-public-anon-key

# Or offline/local demo mode:
flutter run
```

### 4. Run the Web Portal Locally
```bash
python server.py 3000
# Open http://localhost:3000/login.html
```
- **Public Demo Account**: Click **"Try Demo"** (`demo@finwise-app.xyz` / `FinWise2026!`).

### 5. Run Verification & Tests
```bash
# Flutter unit & widget tests
flutter test

# Vercel API syntax check & static parity check
npm run check:api
npm run check:parity

# Node.js API & utility tests
node --test test/ai_purchase_insights_endpoint_test.js test/scan_receipt_api.test.js
```

### 6. Production Deployment
- **Web Portal & Serverless API**: Deployed on **Vercel** (`vercel.json`) serving static assets from `public/` and functions from `api/`. Ensure `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `APP_URL`, and `GEMINI_API_KEY` are configured in Vercel Environment Variables.
- **Flutter Release Build**:
  ```bash
  flutter build apk --release \
    --dart-define=APP_URL=https://www.finwise-app.xyz \
    --dart-define=SUPABASE_URL=https://your-project.supabase.co \
    --dart-define=SUPABASE_ANON_KEY=your-public-anon-key
  ```

---

## 📚 Documentation Index
- [Design System](docs/DESIGN_SYSTEM.md)
- [Testing & Security Report](docs/TESTING_REPORT.md)
- [Backend & Vercel Deployment Guide](docs/BACKEND_DEPLOYMENT.md)
- [Supabase Setup Guide](database/SUPABASE_SETUP.md)
- [Android Setup Guide](docs/ANDROID_SETUP_GUIDE.md)
- [Simulator Flow & Beta Testing Plan (AIO-42)](docs/AIO-42_DESIGN_AND_BETA_REPORT.md)
