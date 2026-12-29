-- ==============================================================================
-- FinWise Smart Ledger Extensions (100% Additive / Non-Destructive)
-- Does NOT modify, rename, or delete any existing tables, columns, or enums.
-- Execute in Supabase SQL Editor after core migrations to enable cloud sync
-- (Web & Flutter also support seamless local fallback when offline or unapplied).
-- ==============================================================================

-- 1. Trip / Event Budgets (pull cross-month expenses out of daily monthly view)
CREATE TABLE IF NOT EXISTS public.smart_trips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name VARCHAR(120) NOT NULL CHECK (char_length(trim(name)) >= 1),
    exclude_from_monthly_budget BOOLEAN NOT NULL DEFAULT true,
    transaction_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_smart_trips_user_id ON public.smart_trips(user_id);
ALTER TABLE public.smart_trips ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "smart_trips_owner_all" ON public.smart_trips;
CREATE POLICY "smart_trips_owner_all"
    ON public.smart_trips FOR ALL TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- 2. Linked Reimbursement Offsets (e.g., paid RM 40, recovered RM 29 -> net RM 11)
CREATE TABLE IF NOT EXISTS public.reimbursement_offsets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    transaction_id TEXT,
    transaction_title VARCHAR(160) NOT NULL,
    paid_amount NUMERIC(12, 2) NOT NULL CHECK (paid_amount > 0),
    expected_recovery NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (expected_recovery >= 0),
    entries JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reimbursement_offsets_user_id ON public.reimbursement_offsets(user_id);
ALTER TABLE public.reimbursement_offsets ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "reimbursement_offsets_owner_all" ON public.reimbursement_offsets;
CREATE POLICY "reimbursement_offsets_owner_all"
    ON public.reimbursement_offsets FOR ALL TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- 3. Internal Account Transfers (MAE <-> TNG <-> ShopeePay <-> Wise <-> Moomoo Cash)
CREATE TABLE IF NOT EXISTS public.account_transfers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    from_account VARCHAR(100) NOT NULL CHECK (char_length(trim(from_account)) >= 1),
    to_account VARCHAR(100) NOT NULL CHECK (char_length(trim(to_account)) >= 1),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    transfer_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_account_transfers_distinct CHECK (from_account <> to_account)
);

CREATE INDEX IF NOT EXISTS idx_account_transfers_user_date ON public.account_transfers(user_id, transfer_date DESC);
ALTER TABLE public.account_transfers ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "account_transfers_owner_all" ON public.account_transfers;
CREATE POLICY "account_transfers_owner_all"
    ON public.account_transfers FOR ALL TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- 4. Account Opening Balances (baseline for per-account reconciliation)
CREATE TABLE IF NOT EXISTS public.account_opening_balances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    account_name VARCHAR(100) NOT NULL CHECK (char_length(trim(account_name)) >= 1),
    opening_balance NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, account_name)
);

CREATE INDEX IF NOT EXISTS idx_account_opening_balances_user_id ON public.account_opening_balances(user_id);
ALTER TABLE public.account_opening_balances ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "account_opening_balances_owner_all" ON public.account_opening_balances;
CREATE POLICY "account_opening_balances_owner_all"
    ON public.account_opening_balances FOR ALL TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- 5. Investment Holdings (Moomoo EOD daily-close portfolio valuation)
CREATE TABLE IF NOT EXISTS public.investment_holdings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    broker VARCHAR(60) NOT NULL DEFAULT 'Moomoo',
    symbol VARCHAR(24) NOT NULL CHECK (char_length(trim(symbol)) >= 1),
    name VARCHAR(120) NOT NULL DEFAULT '',
    shares NUMERIC(16, 6) NOT NULL CHECK (shares >= 0),
    avg_cost NUMERIC(14, 4) NOT NULL CHECK (avg_cost >= 0),
    currency VARCHAR(10) NOT NULL DEFAULT 'USD',
    last_close_price NUMERIC(14, 4),
    previous_close_price NUMERIC(14, 4),
    last_synced_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, broker, symbol)
);

CREATE INDEX IF NOT EXISTS idx_investment_holdings_user_id ON public.investment_holdings(user_id);
ALTER TABLE public.investment_holdings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "investment_holdings_owner_all" ON public.investment_holdings;
CREATE POLICY "investment_holdings_owner_all"
    ON public.investment_holdings FOR ALL TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);
