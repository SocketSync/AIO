# FinWise API Specification

## 1. Serverless AI Endpoints (`api/`)

### `POST /api/scan-receipt`
Extracts merchant name, date, total amount, category, and itemized line items from a receipt image or PDF using Google Gemini Vision.

- **Request Body (`application/json`):**
```json
{
  "imageBase64": "<base64-encoded-jpeg-or-pdf>",
  "mimeType": "image/jpeg",
  "currency": "RM"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "merchant": "Village Grocer",
  "date": "2026-12-16",
  "amount": 68.40,
  "category": "Groceries",
  "items": [
    { "item_name": "Farm Fresh Milk 2L", "quantity": 2, "price": 18.90, "category": "Groceries" }
  ]
}
```
- **Error Handling:** Returns structured JSON with `error`, `rateLimited`, or `allModelsFailed` flags so clients render graceful retry/fallback states.

### `POST /api/ai-purchase-insights`
Analyzes the user's rolling 14-day itemized transactions to surface actionable micro-habit savings tips.

- **Request Body (`application/json`):**
```json
{
  "recentTransactions": [
    { "id": "uuid", "title": "ZUS Coffee", "amount": 13.50, "category": "Food & Dining", "date": "2026-12-15", "receipt_items": [] }
  ],
  "currency": "RM"
}
```
- **Response (`200 OK`):**
```json
{
  "insight": "You spent RM 54.00 on specialty coffee across 4 visits this week...",
  "engine": "Gemini AI"
}
```

## 2. Supabase PostgREST Data Access
- **Transactions CRUD:** All updates and deletes strictly filter by primary key and owner: `.eq('id', txId).eq('user_id', userId)`.
- **Schema-Safe Account Persistence:** Writes `account_id`, `account_name`, and `account_type` columns directly; if a remote environment has not yet applied `database/add_account_columns.sql`, account metadata is transparently encoded in `notes` and stripped from UI display via `stripAccountTag()`.
