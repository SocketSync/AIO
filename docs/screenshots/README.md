# FinWise Presentation Screenshots (`AIO-268`)

Automated, reproducible Playwright capture suite for FinWise presentation decks, release notes, and Sprint 4 demo slides. Captures **Light Mode** and **Dark Mode** across both **Mobile (`390×844` @2x)** and **Desktop (`1280×720` @2x)** viewports using the sanitized Malaysian (`MYR`) demo dataset (`AIO-267`).

---

## Prerequisites

Install Playwright and Chromium once in your local development environment:

```bash
npm install --save-dev playwright
npx playwright install chromium
```

---

## How to Run

### 1. Capture All 24 Presentation Screenshots (Local Auto-Served Build)
Starts a temporary zero-dependency static server serving `public/`, seeds Demo Mode automatically, and saves all 24 PNGs into `docs/screenshots/`:

```bash
node scripts/capture-screenshots.mjs
```

### 2. Capture Against the Live Production Deployment
```bash
node scripts/capture-screenshots.mjs --prod
# or custom URL:
node scripts/capture-screenshots.mjs --base-url=https://www.finwise-app.xyz
```

### 3. Filter by Theme or Viewport
```bash
# Mobile Light Mode only (6 screenshots)
node scripts/capture-screenshots.mjs --only=light --viewport=mobile

# Desktop Dark Mode only (6 screenshots)
node scripts/capture-screenshots.mjs --only=dark --viewport=desktop
```

### 4. Dry-Run Manifest Preview (No Browser Needed)
```bash
node scripts/capture-screenshots.mjs --dry-run
```

---

## Screenshot Mapping (Flows → Files → Features)

File naming convention: `<flow-id>-<theme>-<viewport>.png`

| # | Flow & Feature | Source Route | Light (Mobile / Desktop) | Dark (Mobile / Desktop) | Related Jira Tickets |
|---|---|---|---|---|---|
| 1 | **Sign In** — Compact header, Light/Dark toggle, Demo Account CTA | `login.html` | `01-signin-light-mobile.png`<br>`01-signin-light-desktop.png` | `01-signin-dark-mobile.png`<br>`01-signin-dark-desktop.png` | `AIO-291`, `AIO-56` |
| 2 | **Home / Dashboard** — Hero Balance Card, `Can I buy...?` Pre-Spend Radar, Quick Services, Recent Transactions (sanitized, Bank/E-Wallet logos) | `dashboard.html` | `02-dashboard-light-mobile.png`<br>`02-dashboard-light-desktop.png` | `02-dashboard-dark-mobile.png`<br>`02-dashboard-dark-desktop.png` | `AIO-151`, `AIO-267`, `AIO-290`, `AIO-56` |
| 3 | **Goals / Financial Summary** — Segmented Tabs, Monthly Budget Limit, 3 Seeded MYR Savings Goals with animated progress bars | `summary.html` | `03-goals-summary-light-mobile.png`<br>`03-goals-summary-light-desktop.png` | `03-goals-summary-dark-mobile.png`<br>`03-goals-summary-dark-desktop.png` | `AIO-41`, `AIO-267`, `AIO-56` |
| 4 | **Insights (AI Financial Assistant)** — Interactive `3M`/`6M` Cash Flow Forecast SVG, Behavioral Diagnostics, Multilingual Gemini AI Chat | `insights.html` | `04-insights-ai-light-mobile.png`<br>`04-insights-ai-light-desktop.png` | `04-insights-ai-dark-mobile.png`<br>`04-insights-ai-dark-desktop.png` | `AIO-122`, `AIO-267`, `AIO-56` |
| 5 | **Quick AI Receipt Scan & Split Bill** — TNG-style Shared Equally / Split by Item sheet preloaded with `UTM Arked Cengal` (RM 48.00) | `dashboard.html` | `05-quick-ai-split-bill-light-mobile.png`<br>`05-quick-ai-split-bill-light-desktop.png` | `05-quick-ai-split-bill-dark-mobile.png`<br>`05-quick-ai-split-bill-dark-desktop.png` | `AIO-290`, `AIO-267`, `AIO-56` |
| 6 | **Profile & Account Settings** — Collapsed mobile accordion list, 3-state `Light / Dark / System` theme switcher, Demo Data Reset button | `profile.html` | `06-profile-settings-light-mobile.png`<br>`06-profile-settings-light-desktop.png` | `06-profile-settings-dark-mobile.png`<br>`06-profile-settings-dark-desktop.png` | `AIO-126`, `AIO-291`, `AIO-267`, `AIO-56` |

---

## Presentation Tips
- **Before capturing:** Use **Demo Mode** (`demo@finwise-app.xyz`) — the capture script automatically resets to the deterministic `AIO-267` MYR dataset so balances, 3 savings goals, and split-bill records are crisp and free of test artifacts.
- **No heavy bundles:** All captured assets use the lightweight runtime UI and never load the offline `src/data/benchmarks/` evaluation corpus.
