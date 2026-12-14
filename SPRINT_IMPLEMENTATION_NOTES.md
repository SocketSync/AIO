# AIO-94 through AIO-144 Sprint Batch

| Ticket | Status | Implementation and verification |
| --- | --- | --- |
| AIO-94 | Complete | Logout calls Supabase sign-out, clears local preferences and the in-memory/database caches, then routes to login. Covered by `session_scrubber_service_test.dart`. |
| AIO-99 | Complete | Category filters are available in the Flutter dashboard and web transactions portal. Filtered income, expense, and balance totals now follow the selected filter. Covered by `transaction_filters_test.dart`. |
| AIO-103 | Complete | Transactions have a confirmation flow, immediate optimistic removal, rollback and error feedback on failure, and success feedback. The web portal exports and deletes with status feedback. Covered by `transaction_delete_flow_test.dart`. |
| AIO-107 | Complete | The summary page renders expense and income category totals with percentage shares for the selected reporting period. |
| AIO-110 | Complete | Savings-goal progress, remaining balance, and progress bars are derived from goal amounts. Invalid targets safely show 0% and are not marked completed. Covered by `savings_goal_progress_test.dart`. |
| AIO-118 | Complete | Receipt scanning tries successive Gemini models and then the configured OpenAI vision fallback before returning an inference error. Fallback request timers are cleared reliably. |
| AIO-120 | Complete | The insights endpoint analyzes the latest 14 days of purchases and receipt items; the insights view presents loading, empty, and result states. |
| AIO-124 | Complete | The simulator now projects a selected savings goal using an adjustable monthly contribution and modeled expense savings, including a six-month progress estimate and completion date. Covered by `simulator_sandbox_test.dart`. |
| AIO-127 | Complete | Currency preference is persisted to the profile and local preferences; shared currency formatters are used for application monetary output, including the simulator. |
| AIO-130 | Complete | The web transactions portal exports the currently filtered rows to an escaped UTF-8 CSV download. |
| AIO-135 | Complete | Supabase requests use a shared nine-second timeout helper with retryable error states. |
| AIO-138 | Complete | Demo profile edits, password changes, and account deletion are blocked in UI and service layers. The consolidated migration applies read-only RLS, a profile mutation trigger, and an account-deletion RPC guard. Covered by `demo_protection_test.dart`. |
| AIO-144 | Complete | The responsive web login page authenticates with Supabase email/password, validates input, shows loading and descriptive errors, and redirects after success. |

Database changes for this batch are consolidated in
[`supabase/migrations/aio_sprint_batch.sql`](./supabase/migrations/aio_sprint_batch.sql).

## Verification

Verified from the repository root with `flutter analyze`, `flutter test`, and
`flutter build web`. The full suite includes the focused tests listed above.
The web profile was also checked in-browser with the seeded demo identity; its
read-only banner and disabled controls render after initialization.
