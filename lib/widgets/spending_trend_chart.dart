import 'package:flutter/material.dart';

import '../models/transaction_record.dart';
import '../theme/app_theme.dart';

/// Immutable monthly spending total for trend visualizations (AIO-221).
class SpendingTrendPoint {
  final int year;
  final int month;
  final String label;
  final double totalExpense;

  const SpendingTrendPoint({
    required this.year,
    required this.month,
    required this.label,
    required this.totalExpense,
  });
}

/// Pure aggregation helpers for trailing monthly expense trends (AIO-221).
class SpendingTrendAggregator {
  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static double _round2(double value) => (value * 100).roundToDouble() / 100;

  /// Builds an ordered trailing series of [months] calendar buckets ending at
  /// [referenceDate] (defaults to `DateTime.now()`), summing valid expenses only.
  static List<SpendingTrendPoint> buildMonthlySeries(
    List<TransactionRecord> records, {
    int months = 6,
    DateTime? referenceDate,
  }) {
    final safeMonths = months < 1 ? 1 : months;
    final ref = referenceDate ?? DateTime.now();
    final buckets = <String, double>{};
    final orderedKeys = <({int year, int month, String key, String label})>[];

    for (var offset = safeMonths - 1; offset >= 0; offset--) {
      final dt = DateTime(ref.year, ref.month - offset, 1);
      final key = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
      buckets[key] = 0.0;
      orderedKeys.add((
        year: dt.year,
        month: dt.month,
        key: key,
        label: _monthNames[dt.month - 1],
      ));
    }

    for (final tx in records) {
      if (!tx.isExpense || !tx.amount.isFinite || tx.amount <= 0) continue;
      final key = '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}';
      if (buckets.containsKey(key)) {
        buckets[key] = _round2(buckets[key]! + tx.amount);
      }
    }

    return [
      for (final slot in orderedKeys)
        SpendingTrendPoint(
          year: slot.year,
          month: slot.month,
          label: slot.label,
          totalExpense: buckets[slot.key] ?? 0.0,
        ),
    ];
  }

  /// Computes month-over-month percentage delta comparing the final two buckets.
  /// Returns `null` when fewer than 2 buckets exist or prior month spend is zero.
  static double? computeDeltaPercent(List<SpendingTrendPoint> series) {
    if (series.length < 2) return null;
    final previous = series[series.length - 2].totalExpense;
    final current = series.last.totalExpense;
    if (previous <= 0) return current > 0 ? 100.0 : 0.0;
    return _round2(((current - previous) / previous) * 100);
  }
}

/// Material 3 card displaying monthly expense bars, peak highlight, and MoM delta.
class SpendingTrendChart extends StatelessWidget {
  final List<SpendingTrendPoint> series;
  final String currencySymbol;
  final String title;

  const SpendingTrendChart({
    super.key,
    required this.series,
    this.currencySymbol = 'RM',
    this.title = 'Spending Trend',
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = series.fold<double>(
      0.0,
      (prev, p) => p.totalExpense > prev ? p.totalExpense : prev,
    );
    final hasSpend = maxVal > 0;
    final delta = SpendingTrendAggregator.computeDeltaPercent(series);
    final isIncrease = (delta ?? 0) > 0;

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
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (delta != null && hasSpend)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isIncrease
                          ? AppColors.alertCoralSubtle
                          : AppColors.growthMintSubtle,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${isIncrease ? '+' : ''}${delta.toStringAsFixed(1)}% MoM',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isIncrease
                            ? AppColors.alertCoral
                            : AppColors.secondary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (!hasSpend)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'No expense trend data yet',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: 148,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final point in series)
                      Expanded(
                        child: _TrendBarColumn(
                          point: point,
                          fraction: point.totalExpense / maxVal,
                          isPeak: point.totalExpense == maxVal,
                          currencySymbol: currencySymbol,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrendBarColumn extends StatelessWidget {
  final SpendingTrendPoint point;
  final double fraction;
  final bool isPeak;
  final String currencySymbol;

  const _TrendBarColumn({
    required this.point,
    required this.fraction,
    required this.isPeak,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = fraction.clamp(0.0, 1.0);
    final barHeight = point.totalExpense > 0 ? (96.0 * clamped).clamp(8.0, 96.0) : 4.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            point.totalExpense > 0
                ? point.totalExpense.toStringAsFixed(0)
                : '0',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isPeak ? FontWeight.w700 : FontWeight.w500,
              color: isPeak ? AppColors.primary : AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Tooltip(
            message: '${point.label} ${point.year}: $currencySymbol ${point.totalExpense.toStringAsFixed(2)}',
            child: Container(
              height: barHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isPeak
                    ? AppColors.primary
                    : point.totalExpense > 0
                        ? AppColors.primary.withValues(alpha: 0.35)
                        : AppColors.borderNeutral,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            point.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isPeak ? FontWeight.w700 : FontWeight.w500,
              color: isPeak ? AppColors.textPrimary : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
