import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/recurring_expense_summary.dart';
import '../models/transaction_record.dart';
import '../theme/app_theme.dart';

/// Theme-aware summary card presenting detected recurring bills & commitments (AIO-228).
class RecurringExpenseSummaryCard extends StatelessWidget {
  final List<TransactionRecord> transactions;
  final DateTime? referenceMonth;

  const RecurringExpenseSummaryCard({
    super.key,
    required this.transactions,
    this.referenceMonth,
  });

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final summary = RecurringExpenseAnalyzer.analyze(
      transactions,
      referenceMonth: referenceMonth,
    );
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final dateFmt = DateFormat('d MMM');

    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTheme.cardPadding),
        decoration: BoxDecoration(
          color: semantic.surfaceCard,
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          border: Border.all(color: semantic.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: semantic.chipBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.event_repeat_rounded,
                    color: semantic.accentPrimary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recurring Expense Summary',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: semantic.textPrimary,
                        ),
                      ),
                      Text(
                        summary.hasRecurring
                            ? '${summary.items.length} recurring commitment${summary.items.length == 1 ? '' : 's'} detected'
                            : 'Monthly bills & repeating commitments',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: semantic.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (summary.hasRecurring)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: semantic.badgeExpenseBg,
                      borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                    ),
                    child: Text(
                      '${summary.recurringSharePercent.toStringAsFixed(0)}% of spend',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: semantic.textExpense,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (!summary.hasRecurring)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: semantic.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'No recurring bills detected yet. Log monthly utilities, rent, or subscriptions across months to track fixed commitments.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: semantic.textSecondary,
                  ),
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: semantic.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: semantic.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Monthly Fixed',
                            style: TextStyle(fontSize: 10, color: semantic.textSecondary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            fmt.format(summary.totalMonthlyRecurring),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: semantic.textExpense,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: semantic.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: semantic.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Annualized (12M)',
                            style: TextStyle(fontSize: 10, color: semantic.textSecondary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            fmt.format(summary.totalAnnualizedRecurring),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: semantic.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...summary.items.take(5).map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: semantic.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.displayTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: semantic.textPrimary,
                                ),
                              ),
                              Text(
                                '${item.monthCount} mo${item.monthCount == 1 ? '' : 's'} · Next ~${dateFmt.format(item.nextExpectedDate)}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: semantic.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${fmt.format(item.averageMonthlyAmount)}/mo',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: semantic.textExpense,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
