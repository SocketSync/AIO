-- ==============================================================================
-- FinWise: Investing / Moomoo Portfolio Migration (Additive & Idempotent)
-- Execute in Supabase SQL Editor:
-- https://supabase.com/dashboard/project/vcxxsffdsznmqtpghrss/sql/new
--
-- Table added (zero changes to existing tables or enums):
--   * public.investment_holdings - user stock/ETF holdings synced daily at 7PM MYT
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.investment_holdings (
    id TEXT PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    symbol VARCHAR(24) NOT NULL,
    name VARCHAR(100) NOT NULL DEFAULT '',
    market VARCHAR(16) NOT NULL DEFAULT 'MY' CHECK (market IN ('MY', 'US', 'OTHER')),
    platform VARCHAR(40) NOT NULL DEFAULT 'Moomoo',
    currency VARCHAR(8) NOT NULL DEFAULT 'MYR',
    quantity NUMERIC(18, 6) NOT NULL CHECK (quantity > 0),
    avg_cost NUMERIC(14, 4) NOT NULL CHECK (avg_cost >= 0),
    last_close_price NUMERIC(14, 4),
    previous_close NUMERIC(14, 4),
    last_synced_slot VARCHAR(32),
    last_synced_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_investment_holdings_user_id
    ON public.investment_holdings(user_id);

CREATE INDEX IF NOT EXISTS idx_investment_holdings_symbol
    ON public.investment_holdings(symbol);

CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS set_investment_holdings_updated_at ON public.investment_holdings;
CREATE TRIGGER set_investment_holdings_updated_at
    BEFORE UPDATE ON public.investment_holdings
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();

ALTER TABLE public.investment_holdings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "investment_holdings_owner_all" ON public.investment_holdings;
CREATE POLICY "investment_holdings_owner_all"
    ON public.investment_holdings FOR ALL TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "investment_holdings_demo_all" ON public.investment_holdings;
CREATE POLICY "investment_holdings_demo_all"
    ON public.investment_holdings FOR ALL TO anon
    USING (user_id = '00000000-0000-4000-8000-000000000001'::uuid)
    WITH CHECK (user_id = '00000000-0000-4000-8000-000000000001'::uuid);
