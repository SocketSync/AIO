# FinWise System Architecture

## 1. Overview
FinWise is a cross-platform personal finance & AI advisory application built for Malaysian users, combining:
- **Responsive Mobile-First Web Portal** (`dashboard.html`, `transactions.html`, `summary.html`, `insights.html`, `profile.html`, mirrored in `public/` for Vercel static hosting).
- **Flutter Mobile Client** (`lib/screens/`, `lib/providers/`, `lib/services/`, `lib/models/`, `lib/widgets/`).
- **Serverless AI API Layer** (`api/` on Vercel) powered by Google Gemini Vision & Text models.
- **Cloud Database & Auth** via Supabase PostgreSQL with Row-Level Security (RLS) and Realtime sync.

## 2. High-Level Data Flow
```mermaid
flowchart LR
  User["Web Portal / Flutter App"] -->|Auth & CRUD| Supabase["Supabase Auth + PostgreSQL (RLS)"]
  User -->|Receipt Image / Spending Summary| VercelAPI["Vercel Serverless API (/api/*)"]
  VercelAPI -->|Vision & Advisory Prompts| Gemini["Google Gemini API"]
  Supabase -->|Realtime WebSockets| User
```

## 3. Core Frontend Modules (Web Portal)
| Module | Files | Responsibility |
| :--- | :--- | :--- |
| **Account & Bank Picker** | `account-picker.js` | Seeded BNM-licensed Malaysian commercial, Islamic, digital banks & e-wallets; custom logos; per-record `id:` account cache; schema-safe `[[fw_acc:...]]` notes metadata encoder & `stripAccountTag()` display sanitizer. |
| **Theme Engine** | `theme-manager.js`, `css/finwise-theme.css` | Zero-FOUC Soft Light / Midnight-Slate Dark Mode (`#0B1120` canvas, `#131C31` cards) persisted in `localStorage` (`finwise_theme`) and preserved across logout. |
| **Pre-Spend Decision Radar** | `dashboard.html` (`#canIBuyModal`) | 1-step "Can I Buy This?" traffic-light verdict (`Safe` / `Adjust` / `Hold Off`) computed from live balance, monthly budget, and active goals with one-tap transaction logging. |
| **Goals & Financial Summary** | `summary.html` | Centered month selector, 2-tab switcher (`Goals & Budget` vs `Breakdown & AI`), inline monthly budget limit editing, and quick-start goal presets. |
| **AI Financial Assistant** | `insights.html` | Interactive `3M`/`6M` Cash Flow Forecast with floating tooltips, live-synced Behavioral Diagnostic cards, and Gemini AI chat bubble. |
| **User Profile & Security** | `profile.html` | Collapsible 7-section accordion settings, inline section saves, floating bottom toast, context-aware `Save Photo` / `Export` header action, and safe session-only logout. |

## 4. Parity & Deployment Discipline
All root HTML/JS/CSS assets are mirrored in `public/` so local previews and Vercel production deployments remain 100% identical (verified via `npm run check:parity`).
