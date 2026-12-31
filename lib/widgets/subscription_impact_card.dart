import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/subscription_impact_analyzer.dart';
import '../models/transaction_record.dart';
import '../theme/app_theme.dart';

/// Interactive theme-aware card quantifying subscription burn and cancel savings (AIO-229).
class SubscriptionImpactCard extends StatefulWidget {
  final List<TransactionRecord> transactions;
  final double monthlyBudget;

  const SubscriptionImpactCard({
    super.key,
    required this.transactions,
    this.monthlyBudget = 2500.0,
  });

  @override
  State<SubscriptionImpactCard> createState() => _SubscriptionImpactCardState();
}

class _SubscriptionImpactCardState extends State<SubscriptionImpactCard> {
  final Set<String> _simulatedCancellations = <String>{};

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final report = SubscriptionImpactAnalyzer.analyze(
      widget.transactions,
      monthlyBudget: widget.monthlyBudget,
    );
    final savings = report.simulateCancellation(_simulatedCancellations);
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);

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
                    color: semantic.badgeExpenseBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.subscriptions_outlined,
                    color: semantic.textExpense,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Subscription Impact Analysis',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: semantic.textPrimary,
                        ),
                      ),
                      Text(
                        report.hasSubscriptions
                            ? '${report.budgetSharePercent.toStringAsFixed(1)}% of monthly budget · 5-yr @ 4% yield'
                            : 'Tap subscriptions to simulate cancel savings',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: semantic.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!report.hasSubscriptions)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: semantic.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'No active subscriptions detected in your ledger yet. Recurring services like Spotify, Netflix, iCloud, or Gym memberships will appear here.',
                  style: TextStyle(fontSize: 12, height: 1.4, color: semantic.textSecondary),
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: _ImpactTile(
                      label: 'Annual Burn',
                      value: fmt.format(report.annualTotal),
                      valueColor: semantic.textExpense,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ImpactTile(
                      label: '5-Yr Opportunity',
                      value: fmt.format(report.fiveYearOpportunityCost),
                      valueColor: semantic.accentPrimary,
                    ),
                  ),
                ],
              ),
              if (savings.monthlySaved > 0) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: semantic.badgeIncomeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Cancelling ${_simulatedCancellations.length} saves ${fmt.format(savings.annualSaved)}/yr (${fmt.format(savings.fiveYearSaved)} in 5 yrs).',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: semantic.textIncome,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              ...report.subscriptions.map((sub) {
                final cancelled = _simulatedCancellations.contains(sub.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (cancelled) {
                          _simulatedCancellations.remove(sub.id);
                        } else {
                          _simulatedCancellations.add(sub.id);
                        }
                      });
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: semantic.surfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: cancelled ? semantic.textIncome : semantic.borderSubtle,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            cancelled
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked,
                            size: 18,
                            color: cancelled ? semantic.textIncome : semantic.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sub.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    decoration: cancelled
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    color: semantic.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${fmt.format(sub.annualCost)}/yr · 5-yr: ${fmt.format(sub.fiveYearOpportunityCost)}',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: semantic.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${fmt.format(sub.monthlyCost)}/mo',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: cancelled ? semantic.textIncome : semantic.textExpense,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

class _ImpactTile extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _ImpactTile({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: semantic.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: semantic.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: semantic.textSecondary)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
