-- ==============================================================================
-- FinWise Mobile Application - Database Schema (PostgreSQL / Supabase)
-- Sprint 1: User Profiles, Categorized Transactions, and Security Policies (RLS)
--
-- Table Structure:
--   * public.profiles      - 1:1 with auth.users; user preferences & budget
--   * public.categories    - default expense/income category lookup catalog
--   * public.transactions  - user-owned ledger entries with amount > 0 CHECK
--   * public.savings_goals - defined in database/savings_goals_migration.sql
--
-- Triggers & RPC:
--   * set_profiles_updated_at / set_transactions_updated_at - maintain updated_at
--   * on_auth_user_created  - auto-provisions public.profiles on signup
--   * trg_protect_demo_profile - prevents altering/deleting the demo profile
--   * public.delete_user_account() - SECURITY DEFINER account & data purge RPC
--
-- Row-Level Security (RLS) Expectations:
--   * profiles & transactions enforce strict owner isolation (auth.uid() = id
--     and auth.uid() = user_id); categories are globally read-only (SELECT).
-- ==============================================================================

-- 1. Create Enums
DO $$ BEGIN
    CREATE TYPE transaction_type AS ENUM ('income', 'expense');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 2. Profiles Table
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL UNIQUE,
    display_name TEXT NOT NULL,
    avatar_url TEXT,
    phone VARCHAR(30),
    occupation VARCHAR(100),
    currency VARCHAR(10) DEFAULT 'RM',
    monthly_budget NUMERIC(12, 2) DEFAULT 2500.00,
    password_hash TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Migration safety: ensure modern fields exist if table was already created
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS phone VARCHAR(30);
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS occupation VARCHAR(100);
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS currency VARCHAR(10) DEFAULT 'RM';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS monthly_budget NUMERIC(12, 2) DEFAULT 2500.00;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS password_hash TEXT;

-- 3. Categories Table
CREATE TABLE IF NOT EXISTS public.categories (
    id VARCHAR(50) PRIMARY KEY,
    name TEXT NOT NULL,
    icon_name TEXT NOT NULL,
    color_hex VARCHAR(10) NOT NULL,
    type transaction_type NOT NULL DEFAULT 'expense',
    is_default BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Seed Default Categories
INSERT INTO public.categories (id, name, icon_name, color_hex, type) VALUES
    ('food_dining', 'Food & Dining', 'restaurant', '#FF9800', 'expense'),
    ('transportation', 'Transportation', 'directions_car', '#2196F3', 'expense'),
    ('groceries', 'Groceries', 'shopping_cart', '#4CAF50', 'expense'),
    ('shopping', 'Shopping', 'shopping_bag', '#9C27B0', 'expense'),
    ('entertainment', 'Entertainment', 'sports_esports', '#E91E63', 'expense'),
    ('bills_utilities', 'Bills & Utilities', 'receipt_long', '#F44336', 'expense'),
    ('health_wellness', 'Health & Wellness', 'medical_services', '#009688', 'expense'),
    ('education', 'Education & Self-Care', 'school', '#3F51B5', 'expense'),
    ('salary', 'Salary / Employment', 'payments', '#006C49', 'income'),
    ('freelance', 'Freelance & Side Gig', 'laptop_mac', '#00BCD4', 'income'),
    ('investments', 'Investments & Returns', 'trending_up', '#673AB7', 'income'),
    ('other', 'General / Other', 'category', '#607D8B', 'expense')
ON CONFLICT (id) DO NOTHING;

-- 4. Transactions Table
CREATE TABLE IF NOT EXISTS public.transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title VARCHAR(150) NOT NULL,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    type transaction_type NOT NULL,
    category_id VARCHAR(50) NOT NULL REFERENCES public.categories(id),
    account_type VARCHAR(30),
    account_name VARCHAR(100),
    transaction_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    notes TEXT,
    receipt_items JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Migration safety: ensure receipt_items and account columns exist on existing deployments
ALTER TABLE public.transactions ADD COLUMN IF NOT EXISTS receipt_items JSONB DEFAULT '[]'::jsonb;
ALTER TABLE public.transactions ADD COLUMN IF NOT EXISTS account_type VARCHAR(30);
ALTER TABLE public.transactions ADD COLUMN IF NOT EXISTS account_name VARCHAR(100);

-- 5. Indexes for Query Performance
CREATE INDEX IF NOT EXISTS idx_transactions_user_date ON public.transactions(user_id, transaction_date DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_user_category ON public.transactions(user_id, category_id);

-- 6. Enable Row Level Security (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;

-- 7. RLS Policies for Profiles (Confidentiality: strict owner isolation auth.uid() = id)
DROP POLICY IF EXISTS "Public profiles are readable by owner" ON public.profiles;
DROP POLICY IF EXISTS "Public profiles are readable by all" ON public.profiles;
DROP POLICY IF EXISTS "Profiles are updatable by owner" ON public.profiles;
DROP POLICY IF EXISTS "Profiles are updatable by all" ON public.profiles;
DROP POLICY IF EXISTS "Profiles are insertable by owner" ON public.profiles;
DROP POLICY IF EXISTS "Profiles are insertable by all" ON public.profiles;
DROP POLICY IF EXISTS "Enable all actions for users based on id" ON public.profiles;

CREATE POLICY "Enable all actions for users based on id"
    ON public.profiles FOR ALL TO authenticated
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- 8. RLS Policies for Categories (Default categories readable by all users)
DROP POLICY IF EXISTS "Categories readable by all" ON public.categories;
CREATE POLICY "Categories readable by all"
    ON public.categories FOR SELECT
    USING (true);

-- 9. RLS Policies for Transactions (Confidentiality: strict owner isolation auth.uid() = user_id)
DROP POLICY IF EXISTS "Users can read own transactions" ON public.transactions;
DROP POLICY IF EXISTS "Transactions readable by all" ON public.transactions;
DROP POLICY IF EXISTS "Users can insert own transactions" ON public.transactions;
DROP POLICY IF EXISTS "Transactions insertable by all" ON public.transactions;
DROP POLICY IF EXISTS "Users can update own transactions" ON public.transactions;
DROP POLICY IF EXISTS "Transactions updatable by all" ON public.transactions;
DROP POLICY IF EXISTS "Users can delete own transactions" ON public.transactions;
DROP POLICY IF EXISTS "Transactions deletable by all" ON public.transactions;
DROP POLICY IF EXISTS "Enable all actions for users based on user_id" ON public.transactions;

CREATE POLICY "Enable all actions for users based on user_id"
    ON public.transactions FOR ALL TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- 10. Automatically update updated_at timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS set_profiles_updated_at ON public.profiles;
CREATE TRIGGER set_profiles_updated_at
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS set_transactions_updated_at ON public.transactions;
CREATE TRIGGER set_transactions_updated_at
    BEFORE UPDATE ON public.transactions
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- 11. Auto-create User Profile on Google Auth Signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, display_name, avatar_url, phone, occupation)
    VALUES (
        NEW.id,
        COALESCE(NEW.email, 'user@finwise.app'),
        COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name', split_part(NEW.email, '@', 1), 'FinWise Member'),
        NEW.raw_user_meta_data->>'avatar_url',
        NEW.raw_user_meta_data->>'phone',
        NEW.raw_user_meta_data->>'occupation'
    )
    ON CONFLICT (id) DO UPDATE SET
        email = EXCLUDED.email,
        display_name = COALESCE(EXCLUDED.display_name, profiles.display_name),
        avatar_url = COALESCE(EXCLUDED.avatar_url, profiles.avatar_url),
        phone = COALESCE(EXCLUDED.phone, profiles.phone),
        occupation = COALESCE(EXCLUDED.occupation, profiles.occupation);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- 12. Protect Demo Account Profile from Alteration or Deletion
CREATE OR REPLACE FUNCTION public.protect_demo_profile()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE' AND OLD.id = '00000000-0000-4000-8000-000000000001'::uuid) THEN
        RAISE EXCEPTION 'Demo account profile cannot be deleted. The demo account is strictly reserved for testing input and output transactions.';
    END IF;
    IF (TG_OP = 'UPDATE' AND (OLD.id = '00000000-0000-4000-8000-000000000001'::uuid OR NEW.id = '00000000-0000-4000-8000-000000000001'::uuid)) THEN
        RAISE EXCEPTION 'Demo account profile cannot be altered. The demo account is strictly reserved for testing input and output transactions.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_protect_demo_profile ON public.profiles;
CREATE TRIGGER trg_protect_demo_profile
    BEFORE UPDATE OR DELETE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.protect_demo_profile();

-- 13. Super Secure PostgreSQL RPC: Delete User Account & Purge from Supabase
CREATE OR REPLACE FUNCTION public.delete_user_account()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
    current_user_id UUID;
    current_email TEXT;
    deleted_tx_count INTEGER := 0;
    deleted_goals_count INTEGER := 0;
    deleted_profile_count INTEGER := 0;
    deleted_auth_count INTEGER := 0;
BEGIN
    current_user_id := auth.uid();
    IF current_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required to delete account.';
    END IF;

    -- STRICT SECURITY CHECK: Prohibit deleting the demo account
    IF current_user_id = '00000000-0000-4000-8000-000000000001'::uuid THEN
        RAISE EXCEPTION 'Demo account profile cannot be deleted. The demo account is strictly reserved for testing input and output transactions.';
    END IF;

    SELECT email INTO current_email FROM auth.users WHERE id = current_user_id;
    IF current_email = 'demo@finwise-app.xyz' THEN
        RAISE EXCEPTION 'Demo account profile cannot be deleted. The demo account is strictly reserved for testing input and output transactions.';
    END IF;

    -- 1. Purge all trip groups, split offsets, transactions, and savings goals belonging to this user
    IF to_regclass('public.trip_group_transactions') IS NOT NULL THEN
        EXECUTE 'DELETE FROM public.trip_group_transactions WHERE user_id = $1' USING current_user_id;
    END IF;

    IF to_regclass('public.trip_groups') IS NOT NULL THEN
        EXECUTE 'DELETE FROM public.trip_groups WHERE user_id = $1' USING current_user_id;
    END IF;

    IF to_regclass('public.transaction_split_offsets') IS NOT NULL THEN
        EXECUTE 'DELETE FROM public.transaction_split_offsets WHERE user_id = $1' USING current_user_id;
    END IF;

    IF to_regclass('public.investment_holdings') IS NOT NULL THEN
        EXECUTE 'DELETE FROM public.investment_holdings WHERE user_id = $1' USING current_user_id;
    END IF;

    DELETE FROM public.transactions WHERE user_id = current_user_id;
    GET DIAGNOSTICS deleted_tx_count = ROW_COUNT;

    IF to_regclass('public.savings_goals') IS NOT NULL THEN
        EXECUTE 'DELETE FROM public.savings_goals WHERE user_id = $1' USING current_user_id;
        GET DIAGNOSTICS deleted_goals_count = ROW_COUNT;
    END IF;

    -- 2. Purge user profile
    DELETE FROM public.profiles WHERE id = current_user_id;
    GET DIAGNOSTICS deleted_profile_count = ROW_COUNT;

    -- 3. Purge user from auth.users (cascades sessions, refresh tokens, identities)
    DELETE FROM auth.users WHERE id = current_user_id;
    GET DIAGNOSTICS deleted_auth_count = ROW_COUNT;

    RETURN jsonb_build_object(
        'success', true,
        'deleted_transactions', deleted_tx_count,
        'deleted_savings_goals', deleted_goals_count,
        'profile_deleted', deleted_profile_count > 0,
        'auth_user_deleted', deleted_auth_count > 0,
        'message', 'User profile, transactions, savings goals, and authentication record permanently deleted.'
    );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.delete_user_account() FROM public;
GRANT EXECUTE ON FUNCTION public.delete_user_account() TO authenticated;
