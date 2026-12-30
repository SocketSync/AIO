-- FinWise Additive Migration: Unified Account Columns & Supabase Realtime
-- Idempotent & non-destructive: safe to run multiple times in Supabase SQL Editor.

-- 1. Formally add unified account columns on public.transactions
ALTER TABLE public.transactions
  ADD COLUMN IF NOT EXISTS account_type TEXT;

ALTER TABLE public.transactions
  ADD COLUMN IF NOT EXISTS account_name TEXT;

-- 2. Add all core FinWise tables to supabase_realtime publication for live sync
DO $$
DECLARE
  tbl TEXT;
  target_tables TEXT[] := ARRAY[
    'transactions',
    'savings_goals',
    'trip_groups',
    'trip_group_transactions',
    'transaction_split_offsets',
    'investment_holdings'
  ];
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    FOREACH tbl IN ARRAY target_tables LOOP
      IF EXISTS (
        SELECT 1
        FROM information_schema.tables
        WHERE table_schema = 'public' AND table_name = tbl
      ) AND NOT EXISTS (
        SELECT 1
        FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime'
          AND schemaname = 'public'
          AND tablename = tbl
      ) THEN
        EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I', tbl);
      END IF;
    END LOOP;
  END IF;
END $$;

-- 3. Reload PostgREST schema cache so new columns are immediately visible
NOTIFY pgrst, 'reload schema';
