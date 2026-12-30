# AIO-269: Live Demo Script, Timing & Q&A Speaker Notes

## 1. Presentation Timing (10 Minutes Total)

| Segment | Slides | Duration | Speaker Focus |
|---|---|---|---|
| Problem & Users | Slides 1–3 | 1:30 | Hook with Malaysian multi-format receipt & Manglish pain points |
| Architecture & Dual UI | Slides 4–5 | 1:30 | Show Flutter + Web Portal parity & Supabase RLS diagram |
| **Live Demo** | — | **4:00** | Execute the 5-step demo script below |
| Security, QA & Delivery | Slides 11–13 | 2:00 | Highlight `PR #215` Gemini 3.x fix, XSS/abuse guards, Sprint 1–4 delivery |
| Roadmap & Close | Slide 14 | 1:00 | Future enhancements & Q&A transition |

## 2. Live Demo Script (4 Minutes)
1. **Login & Dashboard (0:30):** Open `finwise-app.xyz`, sign in (or click **Explore the demo**), point out Total Available Balance, Monthly Breakdown, and Dark/Light theme toggle.
2. **Smart Receipt AI Scan (1:00):** Click **`+` Add Transaction** → upload a sample Malaysian receipt → watch Gemini 3.x extract merchant, RM total, custom category, and line items → select Maybank / TNG eWallet → save.
3. **Insights & Multilingual AI Copilot (1:00):** Open **Insights** → show 14-day purchase pattern insight → ask *"如果我今天吃 RM 25 的晚餐会超出 budget 吗?"* and point out live budget math & automatic language matching.
4. **Goals & Scenario Simulator (0:45):** Show a savings goal progress bar, baseline vs boosted months-saved comparison, and toggle a subscription in the Simulator.
5. **Export & Safety (0:45):** Open **Profile** → show **Download My Data** export options and the multi-step **Danger Zone** `DELETE` confirmation guard (do NOT delete the demo account).

## 3. Anticipated Q&A Notes
- **Q: What happens if a Gemini model is deprecated or returns 503/404?**
  - *A:* `api/scan-receipt.js` automatically falls back across `gemini-3.5-flash-lite`, `gemini-3-flash-preview`, `gemini-flash-lite-latest`, and `2.5-*`, skips `{ thought: true }` parts, and dynamically queries `/v1beta/models` if all static models return `404`.
- **Q: How is user financial data kept private?**
  - *A:* API keys stay strictly server-side in headers; Supabase RLS isolates rows per authenticated user ID; `/api/config` exposes public anon configuration only.
- **Q: How do you protect exported CSV files from Excel formula attacks?**
  - *A:* `FinancialDataExporter.escapeCsvCell` prefixes values beginning with `=`, `+`, `-`, or `@` with a leading apostrophe before RFC-4180 quoting.
