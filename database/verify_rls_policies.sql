-- ==============================================================================
-- AIO-136: FinWise Row Level Security (RLS) Verification Script
-- Idempotent verification query & assertions across all 4 core tables.
-- ==============================================================================

-- 1. Verify RLS is enabled on every public FinWise table
DO $$
DECLARE
    tbl TEXT;
    rls_enabled BOOLEAN;
BEGIN
    FOREACH tbl IN ARRAY ARRAY['profiles', 'categories', 'transactions', 'savings_goals']
    LOOP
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

-- 2. Inspect active RLS status and policies across all 4 tables
SELECT
    tablename AS table_name,
    rowsecurity AS rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN ('profiles', 'categories', 'transactions', 'savings_goals')
ORDER BY tablename;

SELECT
    tablename AS table_name,
    policyname AS policy_name,
    cmd AS command,
    roles,
    qual AS using_expression,
    with_check AS with_check_expression
FROM pg_policies
WHERE schemaname = 'public'
  AND tablename IN ('profiles', 'categories', 'transactions', 'savings_goals')
ORDER BY tablename, cmd, policyname;
