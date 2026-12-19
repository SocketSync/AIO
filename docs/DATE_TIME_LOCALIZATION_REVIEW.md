# Date & Time Localization Review (AIO-195)

## Scope Audited
- **Flutter App**:
  - `lib/utils/date_time_formatter.dart` (centralized `AppDateTimeFormatter`)
  - `lib/utils/transaction_date_validator.dart` (date range boundaries: `2000-01-01` through today)
  - `lib/screens/budgets_screen.dart`
  - `lib/screens/add_transaction_screen.dart`
  - `lib/widgets/add_edit_transaction_dialog.dart`
  - `lib/widgets/transaction_card.dart`
  - `lib/widgets/goal_card.dart`
  - `lib/widgets/ai_purchase_insight_card.dart`
- **Web Portal**:
  - `transactions.html` / `public/transactions.html`
  - `insights.html` / `public/insights.html`

## Findings & Fixes
1. **Eliminated hardcoded placeholder month**: `BudgetsScreen` previously displayed `'November 2024'` statically; replaced with dynamic `AppDateTimeFormatter.formatMonthYear(DateTime.now())`.
2. **Removed US-ambiguous numeric date strings (`MM/dd/yyyy`) in transaction forms**: `AddTransactionScreen` and `AddEditTransactionDialog` previously formatted dates as `MM/dd/yyyy`, which is ambiguous for Malaysian/SEA users (`dd/MM/yyyy` default). Standardized both display and semantic labels to `d MMM yyyy` via `AppDateTimeFormatter.formatMediumDate(...)`.
3. **UTC-to-local normalization**: Supabase `timestamptz` payloads parse as UTC `DateTime` values. `AppDateTimeFormatter.toLocalDisplay(...)` normalizes UTC timestamps via `.toLocal()` before formatting in `TransactionCard`, `AiPurchaseInsightCard`, and `GoalCard`.
4. **Safe Intl locale fallback**: Passing an uninitialized locale to `DateFormat(pattern, locale)` throws `LocaleDataException`. `AppDateTimeFormatter` wraps locale-specific formatting with a safe fallback to the default `Intl` locale.
5. **Canonical ISO storage preserved**: Database and API payloads (`yyyy-MM-dd` and ISO-8601) remain standardized via `AppDateTimeFormatter.formatIsoDateOnly(...)`, and `TransactionDateValidator` enforces `[2000-01-01, today]` in local calendar days.
