import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/savings_goal.dart';
import '../models/savings_goal_forecast.dart';
import '../theme/app_theme.dart';

class SavingsGoalForecastSheet extends StatefulWidget {
  final SavingsGoal goal;
  final DateTime? referenceDate;

  const SavingsGoalForecastSheet({
    super.key,
    required this.goal,
    this.referenceDate,
  });

  static Future<void> show(
    BuildContext context,
    SavingsGoal goal, {
    DateTime? referenceDate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SavingsGoalForecastSheet(
          goal: goal,
          referenceDate: referenceDate,
        ),
      ),
    );
  }

  @override
  State<SavingsGoalForecastSheet> createState() =>
      _SavingsGoalForecastSheetState();
}

class _SavingsGoalForecastSheetState extends State<SavingsGoalForecastSheet> {
  static const List<double> _presets = [100, 250, 500];

  final TextEditingController _amountController =
      TextEditingController(text: '250');
  ContributionFrequency _frequency = ContributionFrequency.monthly;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double get _parsedAmount {
    final cleaned = _amountController.text.replaceAll(',', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat('d MMM yyyy');
    final moneyFmt = NumberFormat('#,##0.00');
    final forecast = SavingsGoalForecastCalculator.forecast(
      widget.goal,
      contributionAmount: _parsedAmount,
      frequency: _frequency,
      now: widget.referenceDate,
    );

    final Color statusColor;
    final Color statusBg;
    final String statusLabel;

    switch (forecast.status) {
      case ForecastStatus.completed:
      case ForecastStatus.onTrack:
        statusColor = AppColors.secondary;
        statusBg = AppColors.growthMintSubtle;
        statusLabel = forecast.status == ForecastStatus.completed
            ? 'Completed'
            : 'On Track';
      case ForecastStatus.behindSchedule:
        statusColor = AppColors.alertCoral;
        statusBg = AppColors.alertCoralSubtle;
        statusLabel = 'Behind Schedule';
      case ForecastStatus.noContribution:
        statusColor = AppColors.textMuted;
        statusBg = isDark
            ? const Color(0xFF1E293B)
            : AppColors.surfaceContainerHigh;
        statusLabel = 'Enter Contribution';
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderNeutral,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.timeline_rounded, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Goal Forecast • ${widget.goal.goalName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Remaining: RM ${moneyFmt.format(widget.goal.remainingAmount)} • Target date: ${dateFmt.format(widget.goal.targetDate)}',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            SegmentedButton<ContributionFrequency>(
              segments: const [
                ButtonSegment(
                  value: ContributionFrequency.monthly,
                  label: Text('Monthly'),
                  icon: Icon(Icons.calendar_month, size: 16),
                ),
                ButtonSegment(
                  value: ContributionFrequency.weekly,
                  label: Text('Weekly'),
                  icon: Icon(Icons.date_range, size: 16),
                ),
              ],
              selected: {_frequency},
              onSelectionChanged: (selection) {
                setState(() => _frequency = selection.first);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _frequency == ContributionFrequency.weekly
                    ? 'Weekly contribution (RM)'
                    : 'Monthly contribution (RM)',
                prefixText: 'RM ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _presets
                  .map(
                    (preset) => ActionChip(
                      label: Text('RM ${preset.toInt()}'),
                      onPressed: () {
                        setState(() {
                          _amountController.text = preset.toInt().toString();
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: statusColor.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Estimated Completion',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius:
                              BorderRadius.circular(AppTheme.pillBorderRadius),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    forecast.estimatedCompletionDate != null
                        ? dateFmt.format(forecast.estimatedCompletionDate!)
                        : '—',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    forecast.summaryMessage,
                    style: const TextStyle(fontSize: 12, height: 1.35),
                  ),
                  if (forecast.requiredMonthlyContribution != null &&
                      forecast.requiredMonthlyContribution! > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Suggested monthly to hit target: RM ${moneyFmt.format(forecast.requiredMonthlyContribution!)}/mo',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
