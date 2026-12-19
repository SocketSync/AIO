# AIO-212: Row Level Security (RLS) Policy Review with Test Users

## Scope
Reviewed Supabase PostgreSQL RLS definitions across:
- `database/schema.sql` (`profiles`, `categories`, `transactions`)
- `database/savings_goals_migration.sql` (`savings_goals`)
- `database/security_hardening_cia.sql`
- `database/verify_rls_policies.sql`

## Test-User Isolation Matrix

| Table | Role / Persona | `SELECT` | `INSERT` | `UPDATE` | `DELETE` | Policy Basis |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `public.profiles` | `anon` | Denied (`0` rows) | Denied | Denied | Denied | Authenticated owner-only policy (`auth.uid() = id`) |
| `public.profiles` | User A -> Own row | Allowed | Allowed (`auth.uid() = id`) | Allowed | Owner only (demo protected) | `auth.uid() = id` |
| `public.profiles` | User A -> User B row | Denied (`0` rows) | Denied (`insufficient_privilege`) | Denied (`0` rows) | Denied (`0` rows) | `auth.uid() = id` |
| `public.transactions` | `anon` | Denied (`0` rows) | Denied | Denied | Denied | `auth.uid() = user_id` |
| `public.transactions` | User A -> Own rows | Allowed | Allowed (`auth.uid() = user_id`) | Allowed | Allowed | `auth.uid() = user_id` |
| `public.transactions` | User A -> User B rows | Denied (`0` rows) | Denied (`insufficient_privilege`) | Denied (`0` rows) | Denied (`0` rows) | `auth.uid() = user_id` |
| `public.savings_goals` | `anon` | Denied (`0` rows) | Denied | Denied | Denied | `auth.uid() = user_id` |
| `public.savings_goals` | User A -> Own goals | Allowed | Allowed (`auth.uid() = user_id`) | Allowed | Allowed | `savings_goals_*_own` (`auth.uid() = user_id`) |
| `public.savings_goals` | User A -> User B goals | Denied (`0` rows) | Denied (`insufficient_privilege`) | Denied (`0` rows) | Denied (`0` rows) | `savings_goals_*_own` (`auth.uid() = user_id`) |
| `public.categories` | `authenticated` | Allowed (read-only catalog) | Denied | Denied | Denied | Shared default category lookup |

## Verification Deliverable
Added [supabase/tests/rls_policy_verification.sql](../../supabase/tests/rls_policy_verification.sql), a transactionally isolated (`BEGIN ... ROLLBACK`) SQL assertion script testing `anon`, User A, and User B claims (`SELECT`, `INSERT` spoofing, `UPDATE`, `DELETE`) without leaving test fixtures in live tables.
