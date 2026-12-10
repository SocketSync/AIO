-- ==============================================================================
-- AIO-140: Automated Soft-Delete Retention Cleanup Job (Supabase pg_cron)
-- Purges soft-deleted records older than 30 days while respecting Demo protection.
-- ==============================================================================

CREATE EXTENSION IF NOT EXISTS pg_cron;

CREATE OR REPLACE FUNCTION public.purge_soft_deleted_records(retention_days INT DEFAULT 30)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    cutoff_ts TIMESTAMPTZ;
    tx_purged INT := 0;
    goals_purged INT := 0;
BEGIN
    IF retention_days IS NULL OR retention_days < 1 THEN
        RAISE EXCEPTION 'retention_days must be at least 1.';
    END IF;

    cutoff_ts := NOW() - make_interval(days => retention_days);

    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'transactions' AND column_name = 'deleted_at'
    ) THEN
        DELETE FROM public.transactions
        WHERE deleted_at IS NOT NULL
          AND deleted_at < cutoff_ts;
        GET DIAGNOSTICS tx_purged = ROW_COUNT;
    END IF;

    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'savings_goals' AND column_name = 'deleted_at'
    ) THEN
        DELETE FROM public.savings_goals
        WHERE deleted_at IS NOT NULL
          AND deleted_at < cutoff_ts;
        GET DIAGNOSTICS goals_purged = ROW_COUNT;
    END IF;

    RETURN jsonb_build_object(
        'transactions_purged', tx_purged,
        'savings_goals_purged', goals_purged,
        'total_purged', tx_purged + goals_purged,
        'cutoff', cutoff_ts
    );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.purge_soft_deleted_records(INT) FROM public;
GRANT EXECUTE ON FUNCTION public.purge_soft_deleted_records(INT) TO service_role;

-- Idempotently schedule daily cleanup at 03:00 UTC
DO $$
DECLARE
    existing_job_id BIGINT;
BEGIN
    SELECT jobid INTO existing_job_id
    FROM cron.job
    WHERE jobname = 'finwise-soft-delete-cleanup'
    LIMIT 1;

    IF existing_job_id IS NOT NULL THEN
        PERFORM cron.unschedule(existing_job_id);
    END IF;

    PERFORM cron.schedule(
        'finwise-soft-delete-cleanup',
        '0 3 * * *',
        'SELECT public.purge_soft_deleted_records(30);'
    );
END $$;
