-- ==============================================================================
-- AIO-257: Clean Environment Schema Verification Queries (Supabase / PostgreSQL)
-- Execute AFTER applying all documented migrations in canonical order.
-- ==============================================================================

-- 1. Verify all 4 required public tables exist
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN ('profiles', 'categories', 'transactions', 'savings_goals')
ORDER BY table_name;

-- 2. Verify required modern columns exist
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND (
    (table_name = 'transactions' AND column_name IN ('receipt_items', 'account_type', 'account_name'))
    OR (table_name = 'profiles' AND column_name IN ('username', 'bio', 'theme_preference', 'monthly_budget', 'currency'))
    OR (table_name = 'savings_goals' AND column_name IN ('target_amount', 'current_saved_amount', 'target_date'))
  )
ORDER BY table_name, column_name;

-- 3. Verify default categories seed count (expected >= 12)
SELECT COUNT(*) AS default_category_count FROM public.categories;

-- 4. Verify Row Level Security (RLS) is enabled on all 4 public tables
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN ('profiles', 'categories', 'transactions', 'savings_goals')
ORDER BY tablename;

-- 5. Verify integrity CHECK constraints
SELECT conname, conrelid::regclass AS table_name
FROM pg_constraint
WHERE contype = 'c'
  AND connamespace = 'public'::regnamespace
ORDER BY table_name, conname;

-- 6. Verify required triggers exist
SELECT trigger_name, event_object_table
FROM information_schema.triggers
WHERE event_object_schema IN ('public', 'auth')
  AND trigger_name IN (
    'on_auth_user_created',
    'trg_protect_demo_profile',
    'set_profiles_updated_at',
    'set_transactions_updated_at',
    'trg_savings_goals_updated_at'
  )
ORDER BY trigger_name;

-- 7. Verify delete_user_account() RPC exists
SELECT routine_name, security_type
FROM information_schema.routines
WHERE routine_schema = 'public'
  AND routine_name = 'delete_user_account';
