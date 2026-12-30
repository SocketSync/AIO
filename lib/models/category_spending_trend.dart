import 'transaction_record.dart';

enum TrendDirection { up, down, stable }

class CategoryMonthlyPoint {
  final DateTime month;
  final double amount;

  const CategoryMonthlyPoint({
    required this.month,
    required this.amount,
  });
}

class CategorySpendingTrendItem {
  final String categoryId;
  final List<CategoryMonthlyPoint> monthlyPoints;
  final double previousAmount;
  final double currentAmount;
  final double deltaAmount;
  final double percentChange;
  final TrendDirection direction;

  const CategorySpendingTrendItem({
    required this.categoryId,
    required this.monthlyPoints,
    required this.previousAmount,
    required this.currentAmount,
    required this.deltaAmount,
    required this.percentChange,
    required this.direction,
  });

  double get maxMonthlyAmount {
    double maxValue = 0.0;
    for (final point in monthlyPoints) {
      if (point.amount > maxValue) {
        maxValue = point.amount;
      }
    }
    return maxValue;
  }
}

class CategorySpendingTrendSummary {
  final List<DateTime> months;
  final List<CategorySpendingTrendItem> items;
  final int insufficientDataCategoryCount;

  const CategorySpendingTrendSummary({
    required this.months,
    required this.items,
    required this.insufficientDataCategoryCount,
  });

  bool get hasTrends => items.isNotEmpty;
}

class CategorySpendingTrendCalculator {
  static const double stableThresholdPercent = 2.0;

  /// Computes category-level monthly spending trends across the trailing [months]
  /// calendar months (minimum 2). Only categories with positive spending in at
  /// least 2 distinct months and a positive [previousAmount] are included in
  /// [CategorySpendingTrendSummary.items]; sparse categories are counted in
  /// [CategorySpendingTrendSummary.insufficientDataCategoryCount].
  static CategorySpendingTrendSummary compute(
    Iterable<TransactionRecord> transactions, {
    DateTime? now,
    int months = 3,
  }) {
    final normalizedMonths = months < 2 ? 2 : months;
    final reference = now ?? DateTime.now();
    final monthDates = List<DateTime>.generate(
      normalizedMonths,
      (index) => DateTime(
        reference.year,
        reference.month - (normalizedMonths - 1 - index),
        1,
      ),
    );

    final monthKeys = <String, int>{};
    for (var i = 0; i < monthDates.length; i++) {
      monthKeys[_monthKey(monthDates[i])] = i;
    }

    final buckets = <String, List<double>>{};
    for (final tx in transactions) {
      if (tx.type != TransactionType.expense) continue;
      if (!tx.amount.isFinite || tx.amount <= 0) continue;

      final key = _monthKey(tx.date);
      final bucketIndex = monthKeys[key];
      if (bucketIndex == null) continue;

      final series = buckets.putIfAbsent(
        tx.categoryId,
        () => List<double>.filled(normalizedMonths, 0.0),
      );
      series[bucketIndex] += tx.amount;
    }

    final trendItems = <CategorySpendingTrendItem>[];
    var insufficientCount = 0;

    for (final entry in buckets.entries) {
      final series = entry.value;
      final activeMonthCount = series.where((v) => v > 0).length;
      final previousAmount = series[normalizedMonths - 2];
      final currentAmount = series[normalizedMonths - 1];

      if (activeMonthCount < 2 || previousAmount <= 0) {
        insufficientCount++;
        continue;
      }

      final deltaAmount = currentAmount - previousAmount;
      final percentChange = (deltaAmount / previousAmount) * 100.0;
      final TrendDirection direction;
      if (percentChange > stableThresholdPercent) {
        direction = TrendDirection.up;
      } else if (percentChange < -stableThresholdPercent) {
        direction = TrendDirection.down;
      } else {
        direction = TrendDirection.stable;
      }

      final points = List<CategoryMonthlyPoint>.generate(
        normalizedMonths,
        (i) => CategoryMonthlyPoint(
          month: monthDates[i],
          amount: series[i],
        ),
      );

      trendItems.add(
        CategorySpendingTrendItem(
          categoryId: entry.key,
          monthlyPoints: points,
          previousAmount: previousAmount,
          currentAmount: currentAmount,
          deltaAmount: deltaAmount,
          percentChange: percentChange,
          direction: direction,
        ),
      );
    }

    trendItems.sort((a, b) {
      final byDelta = b.deltaAmount.abs().compareTo(a.deltaAmount.abs());
      if (byDelta != 0) return byDelta;
      final byCurrent = b.currentAmount.compareTo(a.currentAmount);
      if (byCurrent != 0) return byCurrent;
      return a.categoryId.compareTo(b.categoryId);
    });

    return CategorySpendingTrendSummary(
      months: monthDates,
      items: trendItems,
      insufficientDataCategoryCount: insufficientCount,
    );
  }

  static String _monthKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}';
}
