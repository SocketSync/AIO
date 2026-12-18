# FinWise Database Schema (Supabase PostgreSQL)

## 1. Tables

### `public.profiles`
Stores user display preferences, currency, avatar, and monthly spending limit.

| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | `UUID` (PK, FK `auth.users.id`) | User primary key |
| `email` | `TEXT` | Authenticated email |
| `display_name` | `TEXT` | Full name displayed in header & greeting |
| `avatar_url` | `TEXT` | Custom image URL, data URI, or emoji preset |
| `currency` | `VARCHAR(10)` | Default `'RM'` |
| `monthly_budget` | `NUMERIC(12,2)` | Default `2500.00` |

### `public.transactions`
Stores all income and expense records with strict per-user RLS isolation.

| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | `UUID` (PK, default `gen_random_uuid()`) | Unique primary key per record |
| `user_id` | `UUID` (FK `auth.users.id`) | Owner ID enforced by RLS |
| `title` | `TEXT` | Merchant or transaction note |
| `amount` | `NUMERIC(12,2)` | Positive monetary amount |
| `type` | `VARCHAR(16)` | `'income'` or `'expense'` |
| `category_id` | `VARCHAR(64)` | Normalized category slug |
| `account_id` | `VARCHAR(100)` | Account identifier (via `database/add_account_columns.sql`) |
| `account_name` | `VARCHAR(100)` | Bank / e-wallet / Cash display name |
| `account_type` | `VARCHAR(30)` | `'Cash'`, `'Bank'`, `'Digital Bank'`, or `'E-Wallet'` |
| `transaction_date` | `TIMESTAMPTZ` | Transaction date |
| `notes` | `TEXT` | User details (and schema-safe `[[fw_acc:...]]` fallback tag) |
| `receipt_items` | `JSONB` | Array of `{ item_name, quantity, price, category }` |

### `public.savings_goals`
Stores active and completed savings targets (`id`, `user_id`, `goal_name`, `target_amount`, `current_saved_amount`, `target_date`).

## 2. Security & Row-Level Security (RLS)
- RLS is enabled on `profiles`, `transactions`, and `savings_goals`.
- Policies enforce `auth.uid() = user_id` on `SELECT`, `INSERT`, `UPDATE`, and `DELETE` (see `database/verify_rls_policies.sql`).
