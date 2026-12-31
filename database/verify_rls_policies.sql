-- ==============================================================================
-- AIO-136 / Beta 1.0.3: FinWise CIA & Row Level Security (RLS) Verification Script
-- Idempotent verification assertions across all 8 FinWise tables,
-- SECURITY DEFINER search_path locks, and legacy column cleanup.
-- ==============================================================================

-- 1. Verify RLS is enabled on all 8 public FinWise tables
DO $$
DECLARE
    tbl TEXT;
    rls_enabled BOOLEAN;
    target_tables TEXT[] := ARRAY[
        'profiles',
        'categories',
        'transactions',
        'savings_goals',
        'investment_holdings',
        'trip_groups',
        'trip_group_transactions',
        'transaction_split_offsets'
    ];
BEGIN
    FOREACH tbl IN ARRAY target_tables LOOP
        IF to_regclass('public.' || tbl) IS NULL THEN
            RAISE EXCEPTION 'Table missing: public.%', tbl;
        END IF;

        SELECT c.relrowsecurity
        INTO rls_enabled
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public' AND c.relname = tbl;

        IF rls_enabled IS DISTINCT FROM TRUE THEN
            RAISE EXCEPTION 'RLS check failed: public.% does not have rowsecurity enabled.', tbl;
        END IF;
    END LOOP;
END $$;

-- 2. Verify SECURITY DEFINER functions lock search_path
DO $$
DECLARE
    fn_name TEXT;
    fn_config TEXT[];
BEGIN
    FOREACH fn_name IN ARRAY ARRAY['handle_new_user', 'delete_user_account'] LOOP
        SELECT p.proconfig
        INTO fn_config
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public' AND p.proname = fn_name
        LIMIT 1;

        IF fn_config IS NULL OR NOT EXISTS (
            SELECT 1 FROM unnest(fn_config) AS cfg WHERE cfg LIKE 'search_path=%'
        ) THEN
            RAISE EXCEPTION 'search_path lock missing on public.%()', fn_name;
        END IF;
    END LOOP;
END $$;

-- 3. Verify legacy profiles.password_hash column has been removed
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'profiles'
          AND column_name = 'password_hash'
    ) THEN
        RAISE EXCEPTION 'Legacy column public.profiles.password_hash still exists.';
    END IF;
END $$;

-- 4. Inspect active RLS status across all 8 tables
SELECT
    tablename AS table_name,
    rowsecurity AS rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN (
      'profiles',
      'categories',
      'transactions',
      'savings_goals',
      'investment_holdings',
      'trip_groups',
      'trip_group_transactions',
      'transaction_split_offsets'
  )
ORDER BY tablename;

-- 5. Inspect policies across all 8 tables
SELECT
    tablename AS table_name,
    policyname AS policy_name,
    cmd AS command,
    roles
FROM pg_policies
WHERE schemaname = 'public'
  AND tablename IN (
      'profiles',
      'categories',
      'transactions',
      'savings_goals',
      'investment_holdings',
      'trip_groups',
      'trip_group_transactions',
      'transaction_split_offsets'
  )
ORDER BY tablename, cmd, policyname;
