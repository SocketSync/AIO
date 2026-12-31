-- ==============================================================================
-- FinWise: Deep CIA & Database Hardening Migration v2 (Additive & Idempotent)
-- Safe to run multiple times in Supabase SQL Editor:
-- https://supabase.com/dashboard/project/vcxxsffdsznmqtpghrss/sql/new
--
-- Covers:
--   1. Lock search_path on trigger & SECURITY DEFINER functions
--   2. Unified delete_user_account() RPC (all tables + best-effort avatars cleanup)
--   3. Supabase Storage `avatars` bucket limits & owner-only RLS policies
--   4. Drop legacy profiles.password_hash column
--   5. Integrity CHECK constraints (account_type/name length, split entries JSONB)
--   6. Cross-table ownership check on trip_group_transactions
--   7. Ensure profiles + all 6 core sync tables are in supabase_realtime
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. Lock search_path on helper & auth trigger functions
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.protect_demo_profile()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
BEGIN
    IF (TG_OP = 'DELETE' AND OLD.id = '00000000-0000-4000-8000-000000000001'::uuid) THEN
        RAISE EXCEPTION 'Demo account profile cannot be deleted.';
    END IF;
    IF (TG_OP = 'UPDATE' AND (OLD.id = '00000000-0000-4000-8000-000000000001'::uuid OR NEW.id = '00000000-0000-4000-8000-000000000001'::uuid)) THEN
        RAISE EXCEPTION 'Demo account profile cannot be altered.';
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
    INSERT INTO public.profiles (id, email, display_name, avatar_url, currency, monthly_budget)
    VALUES (
        NEW.id,
        COALESCE(NEW.email, 'user@finwise-app.xyz'),
        COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name', split_part(NEW.email, '@', 1), 'FinWise Member'),
        NEW.raw_user_meta_data->>'avatar_url',
        'RM',
        2500.00
    )
    ON CONFLICT (id) DO UPDATE SET
        email = EXCLUDED.email,
        display_name = COALESCE(EXCLUDED.display_name, profiles.display_name),
        avatar_url = COALESCE(EXCLUDED.avatar_url, profiles.avatar_url);
    RETURN NEW;
END;
$$;

-- ------------------------------------------------------------------------------
-- 2. Unified Account Purge RPC (covers all FinWise tables + avatars best-effort)
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.delete_user_account()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, storage, pg_temp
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

    IF current_user_id = '00000000-0000-4000-8000-000000000001'::uuid THEN
        RAISE EXCEPTION 'Demo account profile cannot be deleted.';
    END IF;

    SELECT email INTO current_email FROM auth.users WHERE id = current_user_id;
    IF lower(COALESCE(current_email, '')) = 'demo@finwise-app.xyz' THEN
        RAISE EXCEPTION 'Demo account profile cannot be deleted.';
    END IF;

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

    -- Best-effort purge of avatar images owned by this user
    BEGIN
        IF to_regclass('storage.objects') IS NOT NULL THEN
            DELETE FROM storage.objects
            WHERE bucket_id = 'avatars'
              AND (
                  (storage.foldername(name))[1] = current_user_id::text
                  OR name LIKE (current_user_id::text || '/%')
              );
        END IF;
    EXCEPTION WHEN OTHERS THEN
        NULL;
    END;

    DELETE FROM public.profiles WHERE id = current_user_id;
    GET DIAGNOSTICS deleted_profile_count = ROW_COUNT;

    DELETE FROM auth.users WHERE id = current_user_id;
    GET DIAGNOSTICS deleted_auth_count = ROW_COUNT;

    RETURN jsonb_build_object(
        'success', true,
        'deleted_transactions', deleted_tx_count,
        'deleted_savings_goals', deleted_goals_count,
        'profile_deleted', deleted_profile_count > 0,
        'auth_user_deleted', deleted_auth_count > 0,
        'message', 'User account and associated data permanently deleted.'
    );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.delete_user_account() FROM public;
REVOKE EXECUTE ON FUNCTION public.delete_user_account() FROM anon;
GRANT EXECUTE ON FUNCTION public.delete_user_account() TO authenticated;

-- ------------------------------------------------------------------------------
-- 3. Supabase Storage `avatars` Bucket Limits & Owner-Only RLS Policies
-- ------------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('storage.buckets') IS NOT NULL THEN
        UPDATE storage.buckets
        SET file_size_limit = 5242880,
            allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'image/webp']
        WHERE id = 'avatars';
    END IF;

    IF to_regclass('storage.objects') IS NOT NULL THEN
        EXECUTE 'DROP POLICY IF EXISTS "avatars_public_read" ON storage.objects';
        EXECUTE 'CREATE POLICY "avatars_public_read" ON storage.objects FOR SELECT TO public USING (bucket_id = ''avatars'')';

        EXECUTE 'DROP POLICY IF EXISTS "avatars_owner_insert" ON storage.objects';
        EXECUTE 'CREATE POLICY "avatars_owner_insert" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = ''avatars'' AND (storage.foldername(name))[1] = auth.uid()::text)';

        EXECUTE 'DROP POLICY IF EXISTS "avatars_owner_update" ON storage.objects';
        EXECUTE 'CREATE POLICY "avatars_owner_update" ON storage.objects FOR UPDATE TO authenticated USING (bucket_id = ''avatars'' AND (storage.foldername(name))[1] = auth.uid()::text) WITH CHECK (bucket_id = ''avatars'' AND (storage.foldername(name))[1] = auth.uid()::text)';

        EXECUTE 'DROP POLICY IF EXISTS "avatars_owner_delete" ON storage.objects';
        EXECUTE 'CREATE POLICY "avatars_owner_delete" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = ''avatars'' AND (storage.foldername(name))[1] = auth.uid()::text)';
    END IF;
EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'Skipped storage.objects policy updates due to insufficient_privilege; apply via Storage Dashboard if needed.';
END $$;

-- ------------------------------------------------------------------------------
-- 4. Drop legacy profiles.password_hash column
-- ------------------------------------------------------------------------------
ALTER TABLE public.profiles DROP COLUMN IF EXISTS password_hash;

-- ------------------------------------------------------------------------------
-- 5. Integrity CHECK constraints on account metadata & split entries JSONB
-- ------------------------------------------------------------------------------
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'transactions' AND column_name = 'account_type'
    ) THEN
        ALTER TABLE public.transactions DROP CONSTRAINT IF EXISTS chk_transactions_account_type_len;
        ALTER TABLE public.transactions
            ADD CONSTRAINT chk_transactions_account_type_len
            CHECK (account_type IS NULL OR char_length(account_type) <= 40) NOT VALID;
    END IF;

    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'transactions' AND column_name = 'account_name'
    ) THEN
        ALTER TABLE public.transactions DROP CONSTRAINT IF EXISTS chk_transactions_account_name_len;
        ALTER TABLE public.transactions
            ADD CONSTRAINT chk_transactions_account_name_len
            CHECK (account_name IS NULL OR char_length(account_name) <= 80) NOT VALID;
    END IF;

    IF to_regclass('public.transaction_split_offsets') IS NOT NULL THEN
        ALTER TABLE public.transaction_split_offsets DROP CONSTRAINT IF EXISTS chk_split_offsets_entries_array;
        ALTER TABLE public.transaction_split_offsets
            ADD CONSTRAINT chk_split_offsets_entries_array
            CHECK (jsonb_typeof(entries) = 'array' AND jsonb_array_length(entries) <= 100) NOT VALID;
    END IF;
END $$;

-- ------------------------------------------------------------------------------
-- 6. Cross-table ownership enforcement on trip_group_transactions
-- ------------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('public.trip_group_transactions') IS NOT NULL
       AND to_regclass('public.trip_groups') IS NOT NULL
       AND to_regclass('public.transactions') IS NOT NULL THEN
        EXECUTE 'DROP POLICY IF EXISTS "trip_group_tx_owner_all" ON public.trip_group_transactions';
        EXECUTE $pol$
            CREATE POLICY "trip_group_tx_owner_all"
            ON public.trip_group_transactions FOR ALL TO authenticated
            USING (auth.uid() = user_id)
            WITH CHECK (
                auth.uid() = user_id
                AND EXISTS (
                    SELECT 1 FROM public.trip_groups tg
                    WHERE tg.id = trip_id AND tg.user_id = auth.uid()
                )
                AND EXISTS (
                    SELECT 1 FROM public.transactions tx
                    WHERE tx.id = transaction_id AND tx.user_id = auth.uid()
                )
            )
        $pol$;
    END IF;
END $$;

-- ------------------------------------------------------------------------------
-- 7. Ensure profiles + all 6 core sync tables are included in supabase_realtime
-- ------------------------------------------------------------------------------
DO $$
DECLARE
    tbl TEXT;
    target_tables TEXT[] := ARRAY[
        'profiles',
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

NOTIFY pgrst, 'reload schema';
SELECT 'FinWise CIA Deep Hardening v2 applied successfully!' AS status;
