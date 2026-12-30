# FinWise End-User Guide (`v1.0.0`)

Welcome to **FinWise** — your AI-powered personal finance companion for Malaysia across mobile (Flutter) and the Web Portal.

---

## 1. Getting Started & Authentication
- **Create an Account / Sign In:** Register with email & password or click **Continue with Google** (OAuth 2.0) to sync transactions, categories, accounts, and savings goals securely via Supabase.
- **Demo Mode:** Click **Explore the demo** on the login screen to try FinWise immediately using sample data without creating an account.
- **Forgot Password:** Request a password reset email from the login screen; a 60-second resend cooldown protects your inbox.

## 2. Dashboard & Account Tracking
- **Net Balance & Monthly Summary:** View your Total Available Balance, monthly income vs. expenses, and quick actions right after signing in.
- **Accounts & Payment Methods:** Tag every transaction with **Cash**, a searchable **Malaysian Bank** (Maybank, CIMB, Public Bank, RHB, Hong Leong, Bank Islam, Agrobank, etc.), or an **E-Wallet** (Touch 'n Go eWallet, GrabPay, Boost, ShopeePay). Selected accounts persist on both creation and editing.
- **Month Filters:** Step across months and year boundaries (Dec → Jan) to review historical spending.

## 3. Recording Transactions & Smart Receipt AI
1. Tap **`+`** (or **Add Transaction** on Web).
2. Under **Smart Receipt AI**, capture a photo with your camera or upload a JPG, PNG, WebP, HEIC, or PDF receipt (up to 10MB).
3. FinWise sends the image securely through `/api/scan-receipt` to Gemini 3.x Vision AI, automatically extracting:
   - Merchant name
   - Total amount paid (`RM`)
   - Best-matching category from your live custom categories
   - Date (`YYYY-MM-DD`) and itemized `receipt_items`
4. Review or edit any extracted field before saving.

## 4. Split Bill (Web Portal)
- Open the **Split Bill** tool to divide restaurant, travel, or group receipts equally or by custom item assignment, generating a clear shareable summary for each person.

## 5. Savings Goals & Scenario Comparison
- Create savings goals with a target amount (`RM`) and target date.
- Track progress percentage, remaining balance, and automatic status (`In Progress`, `Completed`, or `Overdue`).
- Use **Savings Scenario Comparison** (`AIO-227`) to compare a baseline monthly deposit against a boosted plan and see how many months sooner you hit your goal.

## 6. Financial Scenario Simulator
- Test "what-if" recurring subscriptions or lifestyle changes on the **Simulator** screen to preview projected monthly cash flow before committing.

## 7. AI Purchase Insights & Multilingual AI Copilot
- **14-Day Purchase Insights:** Summarizes trailing 14-day expenses, top categories, and repeat merchants to highlight actionable savings opportunities.
- **FinWise AI Assistant (`POST /api/ai-chat`):** Ask questions in English, Simplified/Traditional Chinese, Bahasa Melayu, Korean, German, Thai, or natural Manglish/code-switching. Answers reference your live monthly budget, category breakdown, and active goals.

## 8. Theme, Privacy, Data Export & Account Deletion
- **Dark / Light Mode:** Toggle themes from Profile or the portal navbar; preferences persist across sessions.
- **Data Export (`AIO-235` / `AIO-236`):** Export your records as formula-safe **CSV**, full **JSON**, **Markdown digest**, or a **PDF monthly report**.
- **Permanent Account Deletion (`AIO-242`):** Located under Profile → Danger Zone. Download a backup first, tick the irreversible-deletion acknowledgment, confirm your email, and type `DELETE` to permanently remove your account and records.
