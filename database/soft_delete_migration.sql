-- ==============================================================================
-- AIO-140: Soft-Delete Retention Migration
-- Idempotently adds deleted_at columns and partial indexes for active/deleted rows.
-- ==============================================================================

ALTER TABLE IF EXISTS public.transactions
    ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ DEFAULT NULL;

ALTER TABLE IF EXISTS public.savings_goals
    ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ DEFAULT NULL;

-- Partial index for active user transactions
CREATE INDEX IF NOT EXISTS idx_transactions_active_user_date
    ON public.transactions (user_id, transaction_date DESC)
    WHERE deleted_at IS NULL;

-- Partial index for scheduled purge of expired soft-deleted transactions
CREATE INDEX IF NOT EXISTS idx_transactions_deleted_at
    ON public.transactions (deleted_at)
    WHERE deleted_at IS NOT NULL;

-- Partial index for scheduled purge of expired soft-deleted savings goals
DO $$
BEGIN
    IF to_regclass('public.savings_goals') IS NOT NULL THEN
        EXECUTE 'CREATE INDEX IF NOT EXISTS idx_savings_goals_deleted_at ON public.savings_goals (deleted_at) WHERE deleted_at IS NOT NULL';
    END IF;
END $$;
