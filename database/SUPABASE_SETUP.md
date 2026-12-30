# FinWise — Supabase Cloud Database Setup Guide

This guide explains how to connect **FinWise** (both the **Web Portal** and the **Flutter Mobile App**) to **Supabase PostgreSQL** so that user accounts, budgets, categories, and transactions synchronize in real time across all devices.

---

## 1. Create a Free Supabase Project
1. Go to [https://supabase.com/dashboard](https://supabase.com/dashboard) and sign in.
2. Click **New Project**.
3. Enter the project details:
   - **Name**: `FinWise`
   - **Database Password**: Choose a strong password and store it securely in a password manager.
   - **Region**: Select the region closest to you (e.g., `Southeast Asia (Singapore)`).
4. Click **Create new project** and wait ~60 seconds for the PostgreSQL database to initialize.

---

## 2. Run the SQL Schema & Security Hardening Scripts (Canonical Order)
Once your project is ready, open **SQL Editor -> New Query** in the Supabase Dashboard and run these scripts **in exact order**:
1. `database/schema.sql` — Core tables (`profiles`, `categories`, `transactions`), triggers, demo protection, and `delete_user_account()` RPC.
2. `database/add_receipt_items_column.sql` — Ensures `receipt_items` `JSONB` column & GIN index exist.
3. `database/add_account_columns.sql` — Ensures `account_type` and `account_name` columns exist.
4. `database/savings_goals_migration.sql` — Creates `public.savings_goals` with RLS policies.
5. `database/profile_customization_migration.sql` — Adds profile customization fields (`username`, `bio`, `theme_preference`, etc.).
6. `database/add_performance_indexes.sql` — Adds query performance indexes.
7. `database/security_hardening_cia.sql` — Enforces strict CIA Triad RLS policies & `CHECK` constraints.
8. `database/fix_transactions_and_seed_demo.sql` — Fixes UUID generation and seeds `demo@finwise-app.xyz` demo transactions.
9. `database/verify_rls_policies.sql` — Audits RLS coverage on all tables.
10. `database/verify_clean_schema.sql` — Confirms all tables, columns, categories, triggers, constraints, and RPCs.

---

## 3. Get Your Supabase Project URL & Anon Key
1. In the left sidebar, click **Project Settings (Gear Icon)** -> **API**.
2. Copy the following two values:
   - **Project URL**: `https://xxxxxxxxxxxxxxxxxxxx.supabase.co`
   - **Project API Keys (`anon` `public`)**: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...`
   - *Security Warning*: Never expose the `service_role` secret key in frontend code or `.env` files bundled with mobile/web clients.

---

## 4. Connect FinWise to Your Supabase Project

### A. Environment Variables (`.env`)
Copy `.env.example` to `.env` in the root folder and set:
```env
SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

### B. Web Portal (`public/*.html`)
The web portal automatically connects to Supabase using the public `SUPABASE_URL` and `SUPABASE_ANON_KEY` and subscribes to `postgres_changes` for real-time cross-device updates.

---

## 5. How Data Synchronization & Security Work
1. **Authentication (Confidentiality)**: Users register or log in via Supabase Auth (`signUp`, `signInWithPassword`, or `signInWithOAuth`).
2. **Row Level Security (AIO-136)**: PostgreSQL RLS policies strictly enforce `auth.uid() = user_id` (and `auth.uid() = id` on `profiles`):

| Table | `SELECT` | `INSERT` | `UPDATE` | `DELETE` |
| :--- | :--- | :--- | :--- | :--- |
| `public.profiles` | Owner (`auth.uid() = id`) + Demo read-only | Owner (`auth.uid() = id`) | Owner (`auth.uid() = id`, demo trigger blocked) | Owner (`auth.uid() = id`, demo trigger blocked) |
| `public.categories` | Public read-only (`anon`, `authenticated`) | Denied (no policy) | Denied (no policy) | Denied (no policy) |
| `public.transactions` | Owner (`auth.uid() = user_id`) + Demo UUID | Owner (`auth.uid() = user_id`) + Demo UUID | Owner (`auth.uid() = user_id`) + Demo UUID | Owner (`auth.uid() = user_id`) + Demo UUID |
| `public.savings_goals` | Owner (`auth.uid() = user_id`) | Owner (`auth.uid() = user_id`) | Owner (`auth.uid() = user_id`) | Owner (`auth.uid() = user_id`) |

   Run `database/verify_rls_policies.sql` in the Supabase SQL Editor after running `schema.sql`, `savings_goals_migration.sql`, `profile_customization_migration.sql`, and `security_hardening_cia.sql` to verify RLS coverage.
3. **Data Integrity**: Database `CHECK` constraints enforce positive numeric transaction amounts (`amount > 0`), valid transaction types (`income` or `expense`), and non-empty titles.
