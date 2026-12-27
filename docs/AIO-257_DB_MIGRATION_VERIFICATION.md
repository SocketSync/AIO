# AIO-257 — Clean-Environment Database Migration Verification

**Project:** FinWise (`SocketSync/AIO`)  
**Ticket:** AIO-257  

## 1. Canonical Migration Order

| Order | File | Purpose |
| :---: | :--- | :--- |
| 1 | `database/schema.sql` | Core tables, enums, default categories, triggers, `delete_user_account()` RPC |
| 2 | `database/add_receipt_items_column.sql` | Itemized `receipt_items` `JSONB` column & GIN index |
| 3 | `database/add_account_columns.sql` | `account_type` and `account_name` columns |
| 4 | `database/savings_goals_migration.sql` | `public.savings_goals` table, trigger & owner RLS |
| 5 | `database/profile_customization_migration.sql` | Profile customization columns |
| 6 | `database/add_performance_indexes.sql` | Performance indexes |
| 7 | `database/security_hardening_cia.sql` | CIA Triad RLS hardening & `CHECK` constraints |
| 8 | `database/fix_transactions_and_seed_demo.sql` | Seed demo account & sample transactions |
| 9 | `database/verify_rls_policies.sql` | RLS policy audit queries |
| 10 | `database/verify_clean_schema.sql` | Final clean-schema verification queries |

## 2. Automated Verification

Run `node scripts/verify_db_migrations.js` to confirm:
- All 10 files exist in canonical order.
- Every SQL file has balanced `$$` dollar-quotes and balanced parentheses.
- Every migration uses idempotent guards (`IF NOT EXISTS`, `CREATE OR REPLACE`, `DROP ... IF EXISTS`, `ON CONFLICT`).
- All 4 public tables, RLS policies, key triggers (`trg_protect_demo_profile`, `on_auth_user_created`), and `delete_user_account()` RPC are defined.

> **Note:** An optional legacy `supabase/functions/cleanup.sql` path previously mentioned in `README.md` is not present in the repository; scheduled cleanup should be configured directly in Supabase `pg_cron` if needed.
