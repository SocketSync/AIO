-- ==============================================================================
-- AIO-243: Repeatable End-to-End Account Deletion Verification Script
-- Safely wrapped inside BEGIN ... ROLLBACK so no permanent test rows remain.
-- Run in Supabase SQL Editor or clean PostgreSQL test environment.
-- ==============================================================================

BEGIN;

DO $$
DECLARE
    test_uid UUID := gen_random_uuid();
    test_email TEXT := 'aio243-verify-' || replace(test_uid::text, '-', '') || '@example.com';
    rpc_result JSONB;
    demo_blocked BOOLEAN := false;
    remaining_tx INTEGER;
    remaining_goals INTEGER;
    remaining_profiles INTEGER;
    remaining_auth INTEGER;
BEGIN
    -- 1. Seed temporary test user across auth.users -> profiles -> transactions -> savings_goals
    INSERT INTO auth.users (id, email, raw_user_meta_data, aud, role)
    VALUES (test_uid, test_email, '{"full_name": "AIO-243 Test User"}'::jsonb, 'authenticated', 'authenticated');

    INSERT INTO public.profiles (id, email, display_name)
    VALUES (test_uid, test_email, 'AIO-243 Test User')
    ON CONFLICT (id) DO NOTHING;

    INSERT INTO public.transactions (user_id, title, amount, type, category_id)
    VALUES (test_uid, 'AIO-243 Test Expense', 25.50, 'expense', 'food_dining');

    IF to_regclass('public.savings_goals') IS NOT NULL THEN
        EXECUTE
            'INSERT INTO public.savings_goals (user_id, goal_name, target_amount, current_saved_amount, target_date)
             VALUES ($1, $2, $3, $4, $5)'
        USING test_uid, 'AIO-243 Test Goal', 500.00, 100.00, (CURRENT_DATE + INTERVAL '60 days')::date;
    END IF;

    -- 2. Execute delete_user_account() as the test user
    PERFORM set_config('request.jwt.claim.sub', test_uid::text, true);
    PERFORM set_config('request.jwt.claim.role', 'authenticated', true);
    rpc_result := public.delete_user_account();

    IF COALESCE((rpc_result->>'success')::boolean, false) IS NOT TRUE THEN
        RAISE EXCEPTION 'AIO-243 FAIL: RPC did not return success=true (got %)', rpc_result;
    END IF;

    -- 3. Verify zero residual records exist across all 4 tables
    SELECT COUNT(*) INTO remaining_tx FROM public.transactions WHERE user_id = test_uid;
    IF to_regclass('public.savings_goals') IS NOT NULL THEN
        EXECUTE 'SELECT COUNT(*) FROM public.savings_goals WHERE user_id = $1' INTO remaining_goals USING test_uid;
    ELSE
        remaining_goals := 0;
    END IF;
    SELECT COUNT(*) INTO remaining_profiles FROM public.profiles WHERE id = test_uid;
    SELECT COUNT(*) INTO remaining_auth FROM auth.users WHERE id = test_uid;

    IF remaining_tx <> 0 OR remaining_goals <> 0 OR remaining_profiles <> 0 OR remaining_auth <> 0 THEN
        RAISE EXCEPTION 'AIO-243 FAIL: Residual rows found (tx=%, goals=%, profiles=%, auth=%)',
            remaining_tx, remaining_goals, remaining_profiles, remaining_auth;
    END IF;

    -- 4. Verify demo account protection blocks deletion
    PERFORM set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000001', true);
    BEGIN
        PERFORM public.delete_user_account();
    EXCEPTION WHEN OTHERS THEN
        demo_blocked := true;
    END;

    IF NOT demo_blocked THEN
        RAISE EXCEPTION 'AIO-243 FAIL: Demo account deletion was NOT blocked!';
    END IF;

    RAISE NOTICE 'AIO-243 PASS: All records purged cleanly and demo account protected. RPC output: %', rpc_result;
END $$;

ROLLBACK;
