# FinWise Security Hardening Log

Internal maintenance record tracking baseline hardening milestones and follow-up actions. No credentials, tokens, or exploit details are stored in this file.

## Milestone: `AIO-304` — `Beta 1.0.2` (`1.0.2+3`)
- Added tiered server-side rate limiting across AI and market data endpoints.
- Enabled authenticated session header forwarding from Flutter clients.
- Tightened scheduled job authentication to fail-closed verification.
- Restricted browser CORS to approved origins and added a Flutter-compatible Content-Security-Policy (CSP).
- Disabled Android automatic app backup and expanded `.gitignore` for signing keys and local legacy folders.
- Retired older beta releases (`Beta 1.0.0`, `Beta 1.0.1`) from the public version feed, enforced `minSupportedBuildNumber`, and reduced CI mobile artifact retention to 7 days.

## Milestone: `Beta 1.0.3` (`1.0.3+4`) — Deep CIA & Database Hardening
- Applied idempotent PostgreSQL hardening migration (`database/cia_deep_hardening_v2.sql`): locked `search_path` on trigger/RPC functions, owner-only Storage policies for `avatars`, unified `delete_user_account()` cleanup, removed legacy `profiles.password_hash`, added length/JSONB integrity checks, cross-table ownership verification on trip links, and ensured `profiles` Realtime inclusion.
- Expanded `database/verify_rls_policies.sql` to assert RLS, locked `search_path`, and schema hygiene across all 8 tables.
- Upgraded backend API session checks to verify Supabase Bearer tokens with bounded caching and fail-closed fallback.
- Scrubbed user-scoped local preference caches on sign-out and account deletion (while preserving theme preference).
- Scoped Realtime subscriptions with server-side `user_id`/`id` filters.

## Historical `.env` Remediation Checklist
1. **Rotate credentials (mandatory & immediate)**: Regenerate any API keys or database credentials that existed before Sprint 1 and update them in Vercel Environment Variables. Rotation immediately invalidates any prior copies.
2. **Client package safety**: Mobile `.ipa`/`.apk` artifacts only receive public client settings (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, API base URL). Server-only secrets remain strictly in server environment variables.
3. **Optional coordinated Git history scrub** *(only after freezing branches and merging open PRs with all teammates)*:
   - Back up the repository externally first.
   - Run `git filter-repo --path .env --invert-paths` on a fresh mirror clone.
   - Coordinate a single force-push and ask every teammate to re-clone cleanly.
   - Never force-push directly to `main` during active sprint work.
