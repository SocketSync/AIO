---
marp: true
theme: default
paginate: true
header: "FinWise — AI-Powered Personal Finance"
footer: "Team ALL IN ONE | SocketSync/AIO"
---

# Slide 1: FinWise (`v1.0.0`)
### AI-Powered Personal Finance for Malaysia
- **Team:** ALL IN ONE (`SocketSync/AIO`)
- **Platforms:** Flutter Mobile App + Responsive Web Portal
- **Stack:** Flutter, HTML/JS/CSS, Vercel Serverless (Node.js), Supabase PostgreSQL, Gemini 3.x Vision & Chat

---

# Slide 2: Problem Statement
- Manual expense logging causes high drop-off among students and young professionals.
- Malaysian receipts span diverse formats (supermarkets, mamak, e-wallets, bank transfers) and multi-language labels.
- Most budgeting trackers show past totals without pre-spend reasoning or local account context.

---

# Slide 3: Target Users & Value Proposition
- **Primary Users:** University students & young working adults in Malaysia (`MYR / RM`).
- **Core Promise:** Snap a receipt → categorize automatically against your custom categories → understand your real budget impact in seconds.
- **Zero Lock-in:** Export anytime as CSV, JSON, Markdown, or PDF monthly statement.

---

# Slide 4: System Architecture
```mermaid
flowchart LR
  User["User (Mobile Flutter / Web Portal)"] --> Auth["Supabase Auth (Email + Google OAuth)"]
  User --> DB["Supabase Postgres (RLS-Protected)"]
  User --> Scan["POST /api/scan-receipt"]
  User --> Chat["POST /api/ai-chat"]
  User --> Insights["POST /api/ai-purchase-insights"]
  Scan --> Gemini["Gemini 3.x Vision Fallback Chain"]
  Chat --> Gemini
  Insights --> Gemini
```

---

# Slide 5: Dual Client Experience (Flutter + Web)
- Unified Material 3 design tokens (`#1E3A8A` Navy, `#006C49` Emerald, `#6FFBBE` Mint).
- Persistent dark/light theme across both clients.
- Full Malaysian payment account tracking: Cash, local banks (Maybank, CIMB, Public Bank, etc.), and E-Wallets (TNG eWallet, GrabPay, Boost).

---

# Slide 6: Smart Receipt AI (`AIO-38`, `AIO-115`–`AIO-117`)
- Multimodal extraction of merchant, `RM` total, date, dynamic custom category, payment account, and itemized `receipt_items`.
- **Resilience Upgrade (`PR #215`):** Migrated retired Gemini 2.0/2.5 chain to `gemini-3.5-flash-lite` → `gemini-3-flash-preview` → `gemini-flash-lite-latest` with `MINIMAL` thinking config, `{ thought: true }` filtering, and dynamic `/v1beta/models` 404 discovery.
- SHA-256 deduplication cache (10 min TTL) + 10MB & MIME whitelist guards.

---

# Slide 7: Spending Trends & Anomaly Detection (`AIO-221`, `AIO-224`)
- **Monthly Spending Trend Card:** Trailing 6-month bars, peak-month highlight, and MoM percentage delta pill.
- **Unusual Spending Detector:** Flags category spikes (`>= 2x` peer median), same-day duplicate charges, and large single expenses exceeding configured thresholds.

---

# Slide 8: Savings Goals & Scenario Comparison (`AIO-227`, `AIO-49`)
- Tracks goal progress %, remaining balance, and automatic status (`In Progress`, `Completed`, `Overdue`).
- **Savings Scenario Comparison:** Side-by-side baseline vs. boosted monthly contributions with exact `"Saves X months"` acceleration badge.
- **Subscription Sandbox:** Interactive what-if impact testing before committing to recurring expenses.

---

# Slide 9: Multilingual AI Copilot & Action Recommendations (`AIO-231`)
- Matches English, Simplified/Traditional Chinese, Bahasa Melayu, Korean, German, Thai, and natural Manglish code-switching.
- Grounds every verdict in live monthly budget, category caps, savings goals, and recent transactions.
- Quantifies high/medium/low priority actions (overrun trimming, 15% category cap, repeat merchant reduction, goal boost).

---

# Slide 10: Split Bill & Multi-Format Export (`AIO-235`, `AIO-236`)
- **Split Bill:** Equal or itemized group receipt splitting directly in the Web Portal.
- **Export Suite:**
  - Formula-injection-safe **CSV** (neutralizes `=`, `+`, `-`, `@`)
  - Structured **JSON** with summary totals
  - Archivable **Markdown Digest**
  - Dependency-free **PDF 1.4** monthly financial report generator

---

# Slide 11: Security, Privacy & Abuse Protection (`AIO-55`, `AIO-242`, `AIO-247`, `AIO-249`)
- Server-only API keys sent via `x-goog-api-key` headers; `/api/config` exposes public anon keys only.
- Supabase Row Level Security (RLS) isolates every user's transactions, categories, and goals.
- Web XSS sanitizer (`escapeHtml`, `sanitizeUrl`, recursive payload escaping) & sliding-window IP abuse limiter (`429`) + payload size guard (`413`).
- Multi-step account deletion confirmation requiring export reminder, checkbox acknowledgment, email match, and `DELETE`.

---

# Slide 12: Automated Testing & QA Coverage
- **Flutter Unit & Widget Tests:** Domain calculations, trend chart, anomaly detection, savings scenarios, recommendations, exporter, PDF 1.4 binary verification, deletion dialog, icon & splash assets.
- **Node Serverless QA:** E2E security suite (`AIO-55`), XSS sanitization (`AIO-247`), rate limiting (`AIO-249`), post-deployment smoke runner (`AIO-262`), and Gemini receipt fallback tests (`PR #215`).

---

# Slide 13: Delivery Journey (Sprints 1–4)
- **Sprint 1:** Core architecture, auth, Supabase schema, dashboard layout, transaction model.
- **Sprint 2:** Smart Receipt AI backend, OAuth, month filters, account persistence, local offline fallback.
- **Sprint 3:** 14-day AI insights, simulator sandbox, validation/accessibility, RLS & env security audits, QA fixes.
- **Sprint 4:** Spending trends, anomaly detection, scenario comparison, AI recommendations, CSV/JSON/MD/PDF exports, XSS/abuse/E2E QA, final branding, user guide & release notes.

---

# Slide 14: Future Roadmap & Thank You
- Cross-instance Redis / Vercel Firewall edge rate limiting.
- Live DuitNow / bank statement auto-import & recurring bill reminders.
- Native Play Store / App Store release builds generated from `assets/icons/finwise_app_icon.svg`.
- **Thank You — Questions?** (`github.com/SocketSync/AIO`)
