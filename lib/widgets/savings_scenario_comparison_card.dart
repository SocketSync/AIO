import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/savings_goal.dart';
import '../theme/app_theme.dart';

/// Projected timeline for reaching a [SavingsGoal] at a given monthly deposit.
class SavingsScenarioProjection {
  final double monthlyContribution;
  final int monthsToGoal;
  final DateTime projectedCompletionDate;

  const SavingsScenarioProjection({
    required this.monthlyContribution,
    required this.monthsToGoal,
    required this.projectedCompletionDate,
  });
}

/// Paired baseline vs boosted savings scenario comparison (AIO-227).
class SavingsScenarioComparison {
  final SavingsGoal goal;
  final SavingsScenarioProjection baseline;
  final SavingsScenarioProjection boosted;
  final int monthsSaved;
  final bool isAlreadyCompleted;

  const SavingsScenarioComparison({
    required this.goal,
    required this.baseline,
    required this.boosted,
    required this.monthsSaved,
    required this.isAlreadyCompleted,
  });
}

/// Pure calculation engine for comparing monthly savings rates (AIO-227).
class SavingsScenarioCalculator {
  static SavingsScenarioProjection _project({
    required double remaining,
    required double monthlyContribution,
    required DateTime startDate,
  }) {
    if (remaining <= 0) {
      return SavingsScenarioProjection(
        monthlyContribution: monthlyContribution,
        monthsToGoal: 0,
        projectedCompletionDate: DateTime(startDate.year, startDate.month, startDate.day),
      );
    }
    final safeMonthly = monthlyContribution.isFinite && monthlyContribution > 0
        ? monthlyContribution
        : 0.0;
    if (safeMonthly <= 0) {
      return SavingsScenarioProjection(
        monthlyContribution: 0.0,
        monthsToGoal: -1,
        projectedCompletionDate: DateTime(startDate.year + 100, startDate.month, startDate.day),
      );
    }
    final months = (remaining / safeMonthly).ceil();
    return SavingsScenarioProjection(
      monthlyContribution: safeMonthly,
      monthsToGoal: months,
      projectedCompletionDate: DateTime(startDate.year, startDate.month + months, startDate.day),
    );
  }

  /// Compares [baselineMonthly] and [boostedMonthly] deposits against [goal].
  static SavingsScenarioComparison compare({
    required SavingsGoal goal,
    required double baselineMonthly,
    required double boostedMonthly,
    DateTime? startDate,
  }) {
    final anchor = startDate ?? DateTime.now();
    final remaining = goal.remainingAmount;
    final completed = remaining <= 0;

    final baseline = _project(
      remaining: remaining,
      monthlyContribution: baselineMonthly,
      startDate: anchor,
    );
    final boosted = _project(
      remaining: remaining,
      monthlyContribution: boostedMonthly,
      startDate: anchor,
    );

    final monthsSaved = (!completed && baseline.monthsToGoal >= 0 && boosted.monthsToGoal >= 0)
        ? math.max(0, baseline.monthsToGoal - boosted.monthsToGoal)
        : 0;

    return SavingsScenarioComparison(
      goal: goal,
      baseline: baseline,
      boosted: boosted,
      monthsSaved: monthsSaved,
      isAlreadyCompleted: completed,
    );
  }
}

/// Side-by-side Material 3 card contrasting baseline and boosted savings plans.
class SavingsScenarioComparisonCard extends StatelessWidget {
  final SavingsScenarioComparison comparison;
  final String currencySymbol;

  const SavingsScenarioComparisonCard({
    super.key,
    required this.comparison,
    this.currencySymbol = 'RM',
  });

  String _formatMonths(int months) {
    if (months < 0) return 'No ETA';
    if (months == 0) return 'Done';
    return months == 1 ? '1 month' : '$months months';
  }

  @override
  Widget build(BuildContext context) {
    final saved = comparison.monthsSaved;
    final badgeLabel = comparison.isAlreadyCompleted
        ? 'Goal Completed'
        : saved == 1
            ? 'Saves 1 month'
            : 'Saves $saved months';

    return Card(
      color: AppColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        side: const BorderSide(color: AppColors.borderNeutral),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    comparison.goal.goalName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.growthMintSubtle,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _ScenarioColumn(
                    label: 'Baseline Plan',
                    depositText:
                        '$currencySymbol ${comparison.baseline.monthlyContribution.toStringAsFixed(0)}/mo',
                    etaText: _formatMonths(comparison.baseline.monthsToGoal),
                    highlight: false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ScenarioColumn(
                    label: 'Boosted Plan',
                    depositText:
                        '$currencySymbol ${comparison.boosted.monthlyContribution.toStringAsFixed(0)}/mo',
                    etaText: _formatMonths(comparison.boosted.monthsToGoal),
                    highlight: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScenarioColumn extends StatelessWidget {
  final String label;
  final String depositText;
  final String etaText;
  final bool highlight;

  const _ScenarioColumn({
    required this.label,
    required this.depositText,
    required this.etaText,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.primary.withValues(alpha: 0.06)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? AppColors.primary : AppColors.borderNeutral,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            depositText,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            etaText,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
