# FinWise Quick-Start Walkthrough & Troubleshooting FAQ

## 5-Minute Quick Start
1. **Sign In:** Open the FinWise Web Portal or Flutter app and sign in with Google or email/password (or choose **Explore the demo**).
2. **Set Your Monthly Budget:** Open **Profile** → set your currency (`RM`) and monthly budget limit.
3. **Add Your First Receipt:** Click **`+` Add Transaction** → upload a clear receipt photo → confirm the extracted merchant, category, bank/e-wallet account, and amount → click **Save Transaction**.
4. **Create a Goal:** Visit **Goals** → **+ Add New Goal** (e.g., *Emergency Fund*, `RM 3,000`) and monitor progress.
5. **Ask the AI Copilot:** Open **Insights** and ask e.g. *"If I spend RM 25 on lunch today, am I still within budget?"*

## Troubleshooting FAQ

### Why did receipt scanning say "Scan Failed — Retry" or time out?
- Make sure the image is JPG, PNG, WebP, HEIC, or PDF under **10MB** and well lit.
- Temporary upstream spikes on a Gemini model can return `503`; wait a few seconds and click **Rescan**. FinWise automatically falls back across active Gemini 3.x models (`gemini-3.5-flash-lite`, `gemini-3-flash-preview`, `gemini-flash-lite-latest`).

### Why do my older transactions show no bank account?
- Transactions created before account persistence was introduced (`AIO-287`/`AIO-288`) have `null` account metadata. Open **Edit** on any older transaction to assign Cash, a Malaysian Bank, or an E-Wallet.

### How do I back up my data before deleting my account?
- Go to **Profile → Data & Privacy → Download My Data** (JSON) or use the exporter (`CSV`, `JSON`, `Markdown`, or monthly `PDF`). Always confirm the downloaded file opens cleanly before confirming permanent deletion.

### Can FinWise understand Bahasa Melayu, Chinese, or Manglish?
- Yes. The AI Assistant automatically replies in the same language (or mix) you write in while grounding calculations on your live budget and recent transactions.

### Where are my API keys stored?
- Never in browser JavaScript. `GEMINI_API_KEY` and `OPENAI_API_KEY` stay strictly on the Vercel serverless backend and are sent upstream via HTTP request headers.
