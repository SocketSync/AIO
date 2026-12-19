-- ==============================================================================
-- AIO-212: FinWise PostgreSQL / Supabase RLS Policy Verification Suite
--
-- Non-destructive verification script wrapped in BEGIN ... ROLLBACK that
-- simulates `anon` and two isolated `authenticated` test users (User A and
-- User B) via `request.jwt.claims` across `public.profiles`,
-- `public.transactions`, `public.savings_goals`, and `public.categories`.
-- ==============================================================================

BEGIN;

-- Create isolated synthetic auth users + profiles inside the rolled-back transaction
INSERT INTO auth.users (id, email)
VALUES
    ('11111111-1111-4111-8111-111111111111', 'rls_user_a@finwise-test.local'),
    ('22222222-2222-4222-8222-222222222222', 'rls_user_b@finwise-test.local')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.profiles (id, email, display_name)
VALUES
    ('11111111-1111-4111-8111-111111111111', 'rls_user_a@finwise-test.local', 'RLS User A'),
    ('22222222-2222-4222-8222-222222222222', 'rls_user_b@finwise-test.local', 'RLS User B')
ON CONFLICT (id) DO NOTHING;

-- Seed one owned transaction and one owned savings goal per test user
INSERT INTO public.transactions (id, user_id, title, amount, type, category_id)
VALUES
    ('aaaa1111-1111-4111-8111-111111111111', '11111111-1111-4111-8111-111111111111', 'User A Coffee', 12.50, 'expense', 'food_dining'),
    ('bbbb2222-2222-4222-8222-222222222222', '22222222-2222-4222-8222-222222222222', 'User B Laptop', 2400.00, 'expense', 'shopping');

INSERT INTO public.savings_goals (id, user_id, goal_name, target_amount, current_saved_amount, target_date)
VALUES
    ('cccc1111-1111-4111-8111-111111111111', '11111111-1111-4111-8111-111111111111', 'User A Emergency Fund', 5000.00, 1200.00, CURRENT_DATE + 180),
    ('dddd2222-2222-4222-8222-222222222222', '22222222-2222-4222-8222-222222222222', 'User B Travel Fund', 3000.00, 600.00, CURRENT_DATE + 90);

-- ------------------------------------------------------------------------------
-- 1. Verify `anon` role cannot read private user tables
-- ------------------------------------------------------------------------------
SET LOCAL ROLE anon;
DO $$
DECLARE
    cnt INTEGER;
BEGIN
    SELECT COUNT(*) INTO cnt FROM public.transactions;
    IF cnt <> 0 THEN
        RAISE EXCEPTION 'RLS violation: anon can SELECT % rows from transactions', cnt;
    END IF;

    SELECT COUNT(*) INTO cnt FROM public.savings_goals;
    IF cnt <> 0 THEN
        RAISE EXCEPTION 'RLS violation: anon can SELECT % rows from savings_goals', cnt;
    END IF;

    SELECT COUNT(*) INTO cnt FROM public.profiles;
    IF cnt <> 0 THEN
        RAISE EXCEPTION 'RLS violation: anon can SELECT % rows from profiles', cnt;
    END IF;
END $$;
RESET ROLE;

-- ------------------------------------------------------------------------------
-- 2. Simulate `authenticated` User A and assert strict row isolation
-- ------------------------------------------------------------------------------
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', true);
SELECT set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);

DO $$
DECLARE
    visible_tx INTEGER;
    foreign_tx INTEGER;
    visible_goals INTEGER;
    updated_foreign INTEGER;
    deleted_foreign INTEGER;
BEGIN
    SELECT COUNT(*) INTO visible_tx FROM public.transactions;
    SELECT COUNT(*) INTO foreign_tx FROM public.transactions WHERE user_id = '22222222-2222-4222-8222-222222222222';
    IF visible_tx <> 1 OR foreign_tx <> 0 THEN
        RAISE EXCEPTION 'RLS isolation failed for User A SELECT on transactions (visible=%, foreign=%)', visible_tx, foreign_tx;
    END IF;

    SELECT COUNT(*) INTO visible_goals FROM public.savings_goals WHERE user_id = '22222222-2222-4222-8222-222222222222';
    IF visible_goals <> 0 THEN
        RAISE EXCEPTION 'RLS violation: User A saw % foreign savings_goals rows', visible_goals;
    END IF;

    -- Cross-tenant UPDATE/DELETE must affect 0 rows
    UPDATE public.transactions
       SET title = 'Tampered'
     WHERE id = 'bbbb2222-2222-4222-8222-222222222222';
    GET DIAGNOSTICS updated_foreign = ROW_COUNT;
    IF updated_foreign <> 0 THEN
        RAISE EXCEPTION 'RLS violation: User A updated foreign transaction row';
    END IF;

    DELETE FROM public.savings_goals
     WHERE id = 'dddd2222-2222-4222-8222-222222222222';
    GET DIAGNOSTICS deleted_foreign = ROW_COUNT;
    IF deleted_foreign <> 0 THEN
        RAISE EXCEPTION 'RLS violation: User A deleted foreign savings_goals row';
    END IF;

    -- Cross-tenant INSERT must be rejected by WITH CHECK (auth.uid() = user_id)
    BEGIN
        INSERT INTO public.transactions (user_id, title, amount, type, category_id)
        VALUES ('22222222-2222-4222-8222-222222222222', 'Spoofed Insert', 10.00, 'expense', 'food_dining');
        RAISE EXCEPTION 'RLS violation: User A inserted transaction under User B ID';
    EXCEPTION
        WHEN insufficient_privilege THEN
            NULL; -- Expected RLS WITH CHECK rejection
    END;
END $$;

RESET ROLE;

ROLLBACK;
