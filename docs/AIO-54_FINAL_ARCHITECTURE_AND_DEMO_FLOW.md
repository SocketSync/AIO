# AIO-54 — Final System Architecture & End-to-End Demo Flow

**Project:** FinWise (`SocketSync/AIO`)  
**Ticket:** AIO-54  
**Assignee:** Yeoh Keng Wei  
**Production URL:** `https://www.finwise-app.xyz`  

## 1. Executive System Architecture Summary

FinWise connects two synchronized frontends (**Flutter Multi-Platform App** and **Vercel Web Portal**) to **Supabase PostgreSQL 15** (with strict Row Level Security, Google OAuth 2.0, Realtime updates, and atomic account deletion) and **Google Gemini AI** via hardened **Vercel Serverless API routes** that keep all private API keys server-side.

```mermaid
flowchart LR
    subgraph UI["Clients"]
        F["Flutter App\n(Mobile / Web / Desktop)"]
        W["Web Portal\n(finwise-app.xyz)"]
    end

    subgraph API["Vercel Serverless (/api)"]
        V["Validation + AI Safety\n(_validation.js / _ai-safety.js)"]
        E["scan-receipt | ai-purchase-insights\nai-chat | config | accounts | login | transactions | version"]
    end

    subgraph Cloud["Cloud Backend & AI"]
        S["Supabase\n(Auth + PostgreSQL + RLS + Realtime)"]
        G["Google Gemini AI\n(3.5 / 3 / 2.5 Flash-Lite)\n+ OpenAI Failover"]
    end

    F <-->|Supabase SDK + Realtime| S
    W <-->|Supabase JS + Realtime| S
    F -->|HTTPS POST| E
    W -->|HTTPS POST| E
    E --- V
    E -->|Server-Only Key| G
```

> Detailed component and sequence diagrams are documented in `docs/SYSTEM_ARCHITECTURE.md` (AIO-264).

## 2. Pre-Recording Setup Checklist
- [ ] Clean browser window at `1920x1080` (100% zoom) signed out at `https://www.finwise-app.xyz/login`.
- [ ] Demo credentials ready: `demo@finwise-app.xyz` / `FinWise2026!` (or click **"Try Demo"**).
- [ ] Sample clear receipt image (JPG/PNG) ready on desktop for live OCR + Split Bill demo.
- [ ] Screen recorder set to `1080p @ 30fps` with clear microphone audio (OBS / Windows Snipping Tool / Loom).
- [ ] Hide bookmarks bar, desktop notifications, and browser extensions unrelated to the demo.

## 3. Timed 5-Minute End-to-End Demo Script

| Time | Scene | Presenter Action | Narration Highlight |
| :--- | :--- | :--- | :--- |
| **0:00–0:45** | **1. Entry, Auth & Demo Mode** | Open `/login`, toggle Light/Dark mode, click **Try Demo** to enter Dashboard. | Introduce FinWise for UTM students & young professionals; explain Google OAuth 2.0 + Email auth + immutable public demo profile protection. |
| **0:45–1:45** | **2. Dashboard & Real-Time Ledger** | Show Net Balance card, switch month/category filters, search an itemized receipt term (e.g., `Nike`), expand card to reveal `receipt_items` JSONB line items, show default Cash/Bank Account Picker. | Highlight solving "receipt amnesia" and cross-device Supabase Realtime sync protected by owner-only RLS. |
| **1:45–2:45** | **3. Gemini Vision Receipt OCR & Split Bills** | Open Scanner, upload sample receipt image, review extracted merchant/total/line items, click **Split Bill** to divide among friends, save transaction. | Explain Vercel proxy keeping `GEMINI_API_KEY` server-only, 10 MB + MIME validation, SHA-256 caching, and 4-model fallback chain. |
| **2:45–3:30** | **4. Budgets, Threshold Alerts & Goal Forecast** | Open Summary/Budgets tab, show dynamic Budget Threshold Banner (`80%` warning / `100%` alert), open Savings Goal **Forecast**, adjust monthly/weekly contribution. | Show proactive overspending alerts and estimated completion date calculation (`On Track` vs `Behind Schedule`). |
| **3:30–4:25** | **5. Analytics, 14-Day AI Insights, History & Multilingual Chat** | Open Insights tab, show Cash-Flow Forecast (`3M`/`6M`), Category Spending Trends (multi-month), 14-Day AI Insights + History panel, ask AI Assistant a question in English or Chinese/BM mix. | Emphasize AI Safety Review (`_ai-safety.js` + disclaimer), local history retention (max 20), and live-context multilingual Gemini advisor. |
| **4:25–5:00** | **6. What-If Simulator, Terms, Export & Security** | Demo Simulator preset (`Cut Kopi & Lunch`), open Profile -> **Export Data (JSON)** and **Terms of Use**, mention Danger Zone deletion RPC (`delete_user_account()`). | Close with CIA Triad summary (Confidentiality/RLS, Integrity/CHECK constraints, Availability/fallbacks & 100% automated tests). |

## 4. Demo Recovery / Contingency Guide
- **Gemini HTTP 429 / 503 during live recording**: Explain the graceful fallback chain (`smart-pattern-agent` deterministic insights & preset receipt mode) so the app stays usable under rate limits.
- **Slow Wi-Fi**: Pre-open a cached tab of `/dashboard` and `/insights` and mention the 10-second Supabase timeout + local offline cache fallback.

## 5. Video Deliverable Placeholder
- **Demo Video Link / File Path:** _TBD — record using the timed 5-minute script above and paste the final Google Drive / YouTube Unlisted link here before presentation._
