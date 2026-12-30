# FinWise System Architecture (Final v1.0.0)

**Project:** FinWise (`SocketSync/AIO`)  
**Ticket:** AIO-264  
**Production URL:** `https://www.finwise-app.xyz`  

## 1. High-Level System Architecture

```mermaid
flowchart TD
    subgraph Clients["Client Layer"]
        Flutter["Flutter Multi-Platform App\n(Android / iOS / Web / Desktop)\nProviders: AuthService, TransactionProvider,\nSavingsGoalProvider, ProfileProvider, ThemeProvider"]
        WebPortal["Production Web Portal (finwise-app.xyz)\nDashboard, Transactions, Summary, Insights,\nProfile, Terms, Split Bills, Voice/Chat FAB,\nLight/Dark Theme Manager"]
    end

    subgraph Serverless["Vercel Serverless API Layer (/api)"]
        Middleware["Shared Middleware\n(_validation.js: method, shape, size\n_ai-safety.js: certainty, assumption, risk review)"]
        ScanAPI["POST /api/scan-receipt\nMultimodal OCR + MIME/Size Guard (30s)"]
        InsightAPI["POST /api/ai-purchase-insights\n14-Day Pattern Engine + Cache (30s)"]
        ChatAPI["POST /api/ai-chat\nMultilingual Conversational Advisor (30s)"]
        CoreAPI["GET /api/config, /api/accounts,\n/api/transactions, /api/version\nPOST /api/login"]
    end

    subgraph AI["AI Provider Chain"]
        Gemini["Google Gemini API\n(gemini-3.5-flash-lite -> gemini-3-flash-preview\n-> gemini-flash-lite-latest -> gemini-2.5-flash-lite)"]
        OpenAI["OpenAI Failover\n(gpt-4o-mini)"]
    end

    subgraph Supabase["Supabase Cloud Backend"]
        Auth["Supabase Auth\nGoogle OAuth 2.0 + Email/Password"]
        RLS["Row Level Security (RLS)\n& Integrity CHECK Constraints\n(auth.uid() = user_id / id)"]
        Realtime["Supabase Realtime\n(postgres_changes WebSockets)"]
        DB[("PostgreSQL 15\n• public.profiles\n• public.categories (12 default)\n• public.transactions (receipt_items JSONB + GIN)\n• public.savings_goals")]
        Security["Triggers & SECURITY DEFINER RPC\n• on_auth_user_created\n• trg_protect_demo_profile\n• delete_user_account()"]
    end

    Flutter <-->|HTTPS / Supabase SDK| Auth
    WebPortal <-->|HTTPS / Supabase JS v2| Auth
    Auth --> RLS --> DB
    DB --- Security
    DB --> Realtime
    Realtime -.->|Live Sync| Flutter
    Realtime -.->|Live Sync| WebPortal

    Flutter -->|HTTPS REST| ScanAPI
    Flutter -->|HTTPS REST| InsightAPI
    WebPortal -->|HTTPS REST| ScanAPI
    WebPortal -->|HTTPS REST| InsightAPI
    WebPortal -->|HTTPS REST| ChatAPI
    WebPortal -->|HTTPS REST| CoreAPI

    ScanAPI --- Middleware
    InsightAPI --- Middleware
    ChatAPI --- Middleware
    CoreAPI --- Middleware

    ScanAPI -->|x-goog-api-key| Gemini
    InsightAPI -->|x-goog-api-key| Gemini
    ChatAPI -->|x-goog-api-key| Gemini
    ScanAPI -.->|Failover| OpenAI
    InsightAPI -.->|Failover| OpenAI
    ChatAPI -.->|Failover| OpenAI
```

## 2. End-to-End Request & Security Sequence

```mermaid
sequenceDiagram
    actor User
    participant Client as "Flutter / Web Client"
    participant API as "Vercel API (/api)"
    participant Safety as "AI Safety & Validation"
    participant Gemini as "Gemini Vision / Chat"
    participant DB as "Supabase PostgreSQL (RLS)"

    User->>Client: Capture receipt image or ask AI question
    Client->>API: HTTPS POST (JSON payload)
    API->>Safety: Validate method, object shape, size & MIME
    Safety-->>API: OK (or 400/405/413 JSON error)
    API->>Gemini: Multimodal OCR or Chat request (model fallback)
    Gemini-->>API: Structured JSON / text reply
    API->>Safety: Review text (certainty, assumptions, risk flags)
    Safety-->>API: Reviewed text + disclaimer metadata
    API-->>Client: 200 OK JSON response
    User->>Client: Confirm & save transaction (or Split Bill share)
    Client->>DB: INSERT transaction (JWT verified by RLS)
    DB-->>Client: Persisted UUID row + Realtime broadcast
```

## 3. Component Responsibilities

| Layer | Technology | Key Responsibilities |
| :--- | :--- | :--- |
| **Mobile / Cross-Platform UI** | Flutter 3.x (Dart), Material 3, `provider` | Offline-capable ledger, receipt review, budgets & threshold alerts, category trends, goal forecasts, What-If simulator, Terms & JSON export |
| **Web Portal** | HTML5, Tailwind CSS, ES6+, WebRTC, Web Speech API | Production browser portal at `finwise-app.xyz`, webcam OCR, Split Bills, multilingual AI Chat FAB, dark/light theme sync (`public/` parity) |
| **Serverless API Proxy** | Vercel Functions (`Node.js 22.x`, 0 npm runtime deps) | Keeps `GEMINI_API_KEY` & `OPENAI_API_KEY` server-side; enforces input validation, timeouts, caching, model fallback, and safety review |
| **Database & Auth** | Supabase (PostgreSQL 15, Auth, Realtime) | Google OAuth + email auth, strict owner RLS, CHECK constraints, demo profile immutability, atomic `delete_user_account()` RPC |
| **AI Intelligence** | Google Gemini 3.x/2.5 Flash-Lite + OpenAI failover | Receipt OCR line-item extraction, 14-day duplicate pattern insights, multilingual personal finance Q&A |
