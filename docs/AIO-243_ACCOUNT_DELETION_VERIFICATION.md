# AIO-243 — Account Deletion End-to-End Verification

**Project:** FinWise (`SocketSync/AIO`)  
**Ticket:** AIO-243  

## 1. Verification Matrix

| Layer | Component | Verified Behavior |
| :--- | :--- | :--- |
| **PostgreSQL RPC** | `public.delete_user_account()` in `database/schema.sql` & `database/security_hardening_cia.sql` | Atomically deletes `public.transactions`, `public.savings_goals` (guarded with `to_regclass`), `public.profiles`, and `auth.users`, and returns structured counts (`deleted_transactions`, `deleted_savings_goals`, `profile_deleted`, `auth_user_deleted`). |
| **Demo Protection** | `trg_protect_demo_profile` + RPC guard | Rejects deletion of `00000000-0000-4000-8000-000000000001` / `demo@finwise-app.xyz` with an explicit exception. |
| **Flutter Client** | `lib/services/auth_service.dart` (`deleteAccount()`) + `DangerZoneModal` | Requires exact `DELETE` confirmation; invokes RPC with direct RLS fallback; purges local `DatabaseService` records and user-scoped `SharedPreferences` keys; removes registered credentials; signs out and clears `TransactionProvider` & `SavingsGoalProvider`. |
| **Web Portal** | `profile.html` (`delete_user_account` RPC call) | Calls `supabaseClient.rpc('delete_user_account')`, clears local session storage, and redirects to login. |

## 2. Gap Fixed in Sprint 4

- `database/schema.sql`'s copy of `public.delete_user_account()` previously deleted `transactions`, `profiles`, and `auth.users` without explicitly deleting `savings_goals` or returning structured deletion counts. Both `database/schema.sql` and `database/security_hardening_cia.sql` are now aligned and explicitly purge `public.savings_goals`.
- Added `database/verify_account_deletion.sql` (wrapped in `BEGIN; ... ROLLBACK;`) for repeatable verification against any clean Supabase/PostgreSQL environment.

## 3. Automated Evidence

- Flutter E2E suite: `flutter test test/account_deletion_e2e_test.dart`
  - Verifies full signup -> data creation -> `deleteAccount()` -> signed out, local DB empty, provider caches cleared, re-login rejected.
  - Verifies demo account deletion is blocked and session remains active.
  - Verifies `DangerZoneModal` stays disabled until exact uppercase `DELETE` is entered.
- SQL verification script: `database/verify_account_deletion.sql`
