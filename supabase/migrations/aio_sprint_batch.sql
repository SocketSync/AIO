-- ==============================================================================
-- FinWise Sprint Batch Migration (AIO-94 through AIO-144)
-- Target: Supabase / PostgreSQL Cloud Database
-- Safe to run idempotently in the Supabase SQL Editor.
-- ==============================================================================

-- ==============================================================================
-- 1. Currency Preference & Profile Customization Columns (AIO-127, AIO-126)
-- ==============================================================================
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS username VARCHAR(30);
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS bio VARCHAR(160);
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS phone VARCHAR(30);
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS occupation VARCHAR(100);
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS currency VARCHAR(10) DEFAULT 'RM';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS monthly_budget NUMERIC(12, 2) DEFAULT 2500.00;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS theme_preference VARCHAR(10) DEFAULT 'system';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS ai_insights_enabled BOOLEAN DEFAULT true;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS overspending_alerts_enabled BOOLEAN DEFAULT true;

UPDATE public.profiles
SET currency = 'RM'
WHERE currency IS NULL OR currency NOT IN ('RM', 'USD', 'SGD', 'EUR', 'GBP');

ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS chk_profiles_currency_valid;
ALTER TABLE public.profiles ADD CONSTRAINT chk_profiles_currency_valid
    CHECK (currency IN ('RM', 'USD', 'SGD', 'EUR', 'GBP'));

-- ==============================================================================
-- 2. Transactions Schema Columns & Performance Indexes (AIO-99, AIO-120, AIO-135)
-- ==============================================================================
ALTER TABLE public.transactions ADD COLUMN IF NOT EXISTS account_type VARCHAR(30);
ALTER TABLE public.transactions ADD COLUMN IF NOT EXISTS account_name VARCHAR(100);
ALTER TABLE public.transactions ADD COLUMN IF NOT EXISTS receipt_items JSONB DEFAULT '[]'::jsonb;

CREATE INDEX IF NOT EXISTS idx_transactions_user_date
    ON public.transactions (user_id, transaction_date DESC);

CREATE INDEX IF NOT EXISTS idx_transactions_user_category
    ON public.transactions (user_id, category_id);

-- ==============================================================================
-- 3. Savings Goals Schema & Owner-Scoped RLS (AIO-110)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.savings_goals (
    id                   UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id              UUID           NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    goal_name            TEXT           NOT NULL,
    target_amount        NUMERIC(12, 2) NOT NULL CHECK (target_amount > 0),
    current_saved_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (current_saved_amount >= 0),
    target_date          DATE           NOT NULL,
    created_at           TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ    NOT NULL DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_savings_goals_updated_at ON public.savings_goals;
CREATE TRIGGER trg_savings_goals_updated_at
    BEFORE UPDATE ON public.savings_goals
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.savings_goals ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "savings_goals_select_own" ON public.savings_goals;
CREATE POLICY "savings_goals_select_own"
    ON public.savings_goals FOR SELECT TO authenticated
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "savings_goals_insert_own" ON public.savings_goals;
CREATE POLICY "savings_goals_insert_own"
    ON public.savings_goals FOR INSERT TO authenticated
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "savings_goals_update_own" ON public.savings_goals;
CREATE POLICY "savings_goals_update_own"
    ON public.savings_goals FOR UPDATE TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "savings_goals_delete_own" ON public.savings_goals;
CREATE POLICY "savings_goals_delete_own"
    ON public.savings_goals FOR DELETE TO authenticated
    USING (auth.uid() = user_id);

CREATE INDEX IF NOT EXISTS idx_savings_goals_user_id
    ON public.savings_goals (user_id);

-- ==============================================================================
-- 4. Demo Account Profile Protection (AIO-138)
-- Strictly blocks INSERT, UPDATE, and DELETE on the shared demo profile
-- (00000000-0000-4000-8000-000000000001 / demo@finwise-app.xyz) via BOTH
-- Row Level Security policies and BEFORE UPDATE/DELETE trigger + RPC guard.
-- ==============================================================================
CREATE OR REPLACE FUNCTION public.is_demo_user_id(uid UUID)
RETURNS BOOLEAN
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT uid = '00000000-0000-4000-8000-000000000001'::uuid;
$$;

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Enable all actions for users based on id" ON public.profiles;
DROP POLICY IF EXISTS "Public profiles are readable by owner" ON public.profiles;
DROP POLICY IF EXISTS "Public profiles are readable by all" ON public.profiles;
DROP POLICY IF EXISTS "Profiles are updatable by owner" ON public.profiles;
DROP POLICY IF EXISTS "Profiles are updatable by all" ON public.profiles;
DROP POLICY IF EXISTS "Profiles are insertable by owner" ON public.profiles;
DROP POLICY IF EXISTS "Profiles are insertable by all" ON public.profiles;
DROP POLICY IF EXISTS "Allow demo profile operations" ON public.profiles;
DROP POLICY IF EXISTS "Allow demo profile read only" ON public.profiles;
DROP POLICY IF EXISTS "profiles_select_own_or_demo" ON public.profiles;
DROP POLICY IF EXISTS "profiles_insert_own_non_demo" ON public.profiles;
DROP POLICY IF EXISTS "profiles_update_own_non_demo" ON public.profiles;
DROP POLICY IF EXISTS "profiles_delete_own_non_demo" ON public.profiles;

-- Allow authenticated owners to read their own profile and allow read-only demo profile SELECT
CREATE POLICY "profiles_select_own_or_demo"
    ON public.profiles FOR SELECT TO anon, authenticated
    USING (
        auth.uid() = id
        OR id = '00000000-0000-4000-8000-000000000001'::uuid
    );

-- Block inserting new rows as the demo profile
CREATE POLICY "profiles_insert_own_non_demo"
    ON public.profiles FOR INSERT TO authenticated
    WITH CHECK (
        auth.uid() = id
        AND NOT public.is_demo_user_id(id)
        AND lower(COALESCE(email, '')) <> 'demo@finwise-app.xyz'
    );

-- Block updating the demo profile row even when signed in as demo
CREATE POLICY "profiles_update_own_non_demo"
    ON public.profiles FOR UPDATE TO authenticated
    USING (
        auth.uid() = id
        AND NOT public.is_demo_user_id(id)
        AND lower(COALESCE(email, '')) <> 'demo@finwise-app.xyz'
    )
    WITH CHECK (
        auth.uid() = id
        AND NOT public.is_demo_user_id(id)
        AND lower(COALESCE(email, '')) <> 'demo@finwise-app.xyz'
    );

-- Block deleting the demo profile row
CREATE POLICY "profiles_delete_own_non_demo"
    ON public.profiles FOR DELETE TO authenticated
    USING (
        auth.uid() = id
        AND NOT public.is_demo_user_id(id)
        AND lower(COALESCE(email, '')) <> 'demo@finwise-app.xyz'
    );

-- Trigger defense-in-depth for demo profile protection
CREATE OR REPLACE FUNCTION public.protect_demo_profile()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE' AND (
        OLD.id = '00000000-0000-4000-8000-000000000001'::uuid
        OR lower(COALESCE(OLD.email, '')) = 'demo@finwise-app.xyz'
    )) THEN
        RAISE EXCEPTION 'Demo account profile cannot be deleted. The demo account is strictly reserved for demonstration.';
    END IF;
    IF (TG_OP = 'UPDATE' AND (
        OLD.id = '00000000-0000-4000-8000-000000000001'::uuid
        OR NEW.id = '00000000-0000-4000-8000-000000000001'::uuid
        OR lower(COALESCE(OLD.email, '')) = 'demo@finwise-app.xyz'
        OR lower(COALESCE(NEW.email, '')) = 'demo@finwise-app.xyz'
    )) THEN
        RAISE EXCEPTION 'Demo account profile cannot be altered. The demo account is strictly reserved for demonstration.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_protect_demo_profile ON public.profiles;
CREATE TRIGGER trg_protect_demo_profile
    BEFORE UPDATE OR DELETE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.protect_demo_profile();

-- Update delete_user_account() RPC to guarantee demo protection + purge savings_goals
CREATE OR REPLACE FUNCTION public.delete_user_account()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
    current_user_id UUID;
    current_email TEXT;
BEGIN
    current_user_id := auth.uid();
    IF current_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required to delete account.';
    END IF;

    IF current_user_id = '00000000-0000-4000-8000-000000000001'::uuid THEN
        RAISE EXCEPTION 'Demo account profile cannot be deleted. The demo account is strictly reserved for demonstration.';
    END IF;

    SELECT email INTO current_email FROM auth.users WHERE id = current_user_id;
    IF lower(COALESCE(current_email, '')) = 'demo@finwise-app.xyz' THEN
        RAISE EXCEPTION 'Demo account profile cannot be deleted. The demo account is strictly reserved for demonstration.';
    END IF;

    DELETE FROM public.transactions WHERE user_id = current_user_id;
    DELETE FROM public.savings_goals WHERE user_id = current_user_id;
    DELETE FROM public.profiles WHERE id = current_user_id;
    DELETE FROM auth.users WHERE id = current_user_id;

    RETURN jsonb_build_object(
        'success', true,
        'message', 'User profile, transactions, savings goals, and authentication record permanently deleted.'
    );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.delete_user_account() FROM public;
GRANT EXECUTE ON FUNCTION public.delete_user_account() TO authenticated;
