-- ==============================================================================
-- FinWise: Trip Groups & Split/Payback Offsets Migration (Additive & Idempotent)
-- Execute in Supabase SQL Editor:
-- https://supabase.com/dashboard/project/vcxxsffdsznmqtpghrss/sql/new
--
-- Tables added (zero changes to existing tables or enums):
--   * public.trip_groups                - named cross-month trip groups (e.g. Japan27)
--   * public.trip_group_transactions    - links expense transactions to trip groups
--   * public.transaction_split_offsets  - equal split & partial payback entries per expense
-- ==============================================================================

-- 1. Trip Groups Table
CREATE TABLE IF NOT EXISTS public.trip_groups (
    id TEXT PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    name VARCHAR(60) NOT NULL CHECK (char_length(trim(name)) >= 1),
    budget NUMERIC(12, 2) CHECK (budget IS NULL OR (budget > 0 AND budget <= 1000000000)),
    note VARCHAR(200) NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Trip Group <-> Transactions Link Table
CREATE TABLE IF NOT EXISTS public.trip_group_transactions (
    transaction_id UUID PRIMARY KEY REFERENCES public.transactions(id) ON DELETE CASCADE,
    trip_id TEXT NOT NULL REFERENCES public.trip_groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Per-Transaction Split / Payback Offsets Table
CREATE TABLE IF NOT EXISTS public.transaction_split_offsets (
    transaction_id UUID PRIMARY KEY REFERENCES public.transactions(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    mode VARCHAR(16) NOT NULL DEFAULT 'payback' CHECK (mode IN ('payback', 'equal')),
    people_count INTEGER NOT NULL DEFAULT 1 CHECK (people_count >= 1 AND people_count <= 99),
    entries JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Performance Indexes
CREATE INDEX IF NOT EXISTS idx_trip_groups_user_id
    ON public.trip_groups(user_id);

CREATE INDEX IF NOT EXISTS idx_trip_group_tx_user_trip
    ON public.trip_group_transactions(user_id, trip_id);

CREATE INDEX IF NOT EXISTS idx_tx_split_offsets_user_id
    ON public.transaction_split_offsets(user_id);

-- 5. Updated-at Triggers (reuse existing helper function safely)
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS set_trip_groups_updated_at ON public.trip_groups;
CREATE TRIGGER set_trip_groups_updated_at
    BEFORE UPDATE ON public.trip_groups
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS set_tx_split_offsets_updated_at ON public.transaction_split_offsets;
CREATE TRIGGER set_tx_split_offsets_updated_at
    BEFORE UPDATE ON public.transaction_split_offsets
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();

-- 6. Enable Row-Level Security (RLS)
ALTER TABLE public.trip_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trip_group_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transaction_split_offsets ENABLE ROW LEVEL SECURITY;

-- 7. Strict Owner Policies (authenticated) + Scoped Demo Account Policies (anon)
DROP POLICY IF EXISTS "trip_groups_owner_all" ON public.trip_groups;
CREATE POLICY "trip_groups_owner_all"
    ON public.trip_groups FOR ALL TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "trip_groups_demo_all" ON public.trip_groups;
CREATE POLICY "trip_groups_demo_all"
    ON public.trip_groups FOR ALL TO anon
    USING (user_id = '00000000-0000-4000-8000-000000000001'::uuid)
    WITH CHECK (user_id = '00000000-0000-4000-8000-000000000001'::uuid);

DROP POLICY IF EXISTS "trip_group_tx_owner_all" ON public.trip_group_transactions;
CREATE POLICY "trip_group_tx_owner_all"
    ON public.trip_group_transactions FOR ALL TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "trip_group_tx_demo_all" ON public.trip_group_transactions;
CREATE POLICY "trip_group_tx_demo_all"
    ON public.trip_group_transactions FOR ALL TO anon
    USING (user_id = '00000000-0000-4000-8000-000000000001'::uuid)
    WITH CHECK (user_id = '00000000-0000-4000-8000-000000000001'::uuid);

DROP POLICY IF EXISTS "tx_split_offsets_owner_all" ON public.transaction_split_offsets;
CREATE POLICY "tx_split_offsets_owner_all"
    ON public.transaction_split_offsets FOR ALL TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "tx_split_offsets_demo_all" ON public.transaction_split_offsets;
CREATE POLICY "tx_split_offsets_demo_all"
    ON public.transaction_split_offsets FOR ALL TO anon
    USING (user_id = '00000000-0000-4000-8000-000000000001'::uuid)
    WITH CHECK (user_id = '00000000-0000-4000-8000-000000000001'::uuid);
