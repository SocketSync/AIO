import '../models/category_item.dart';
import '../models/transaction_record.dart';

/// Aggregated spending metrics for a single category inside the 14-day window.
class CategoryTrend {
  final String categoryId;
  final String categoryName;
  final double total;
  final int transactionCount;
  final double sharePercent;

  const CategoryTrend({
    required this.categoryId,
    required this.categoryName,
    required this.total,
    required this.transactionCount,
    required this.sharePercent,
  });
}

/// Frequency and total amount summary for a recurring merchant.
class MerchantFrequency {
  final String merchant;
  final double total;
  final int count;

  const MerchantFrequency({
    required this.merchant,
    required this.total,
    required this.count,
  });
}

/// Complete 14-day purchase history aggregation and AI prompt payload (AIO-50).
class PurchaseWindowSummary {
  final int windowDays;
  final DateTime asOf;
  final int transactionCount;
  final double totalSpent;
  final double dailyAverage;
  final List<CategoryTrend> categoryTrends;
  final List<MerchantFrequency> topMerchants;
  final List<MerchantFrequency> repeatMerchants;

  const PurchaseWindowSummary({
    required this.windowDays,
    required this.asOf,
    required this.transactionCount,
    required this.totalSpent,
    required this.dailyAverage,
    required this.categoryTrends,
    required this.topMerchants,
    required this.repeatMerchants,
  });

  /// Serializes the summary into a backend-compatible JSON payload.
  Map<String, dynamic> toPayload({String currency = 'RM'}) {
    return {
      'windowDays': windowDays,
      'asOf': asOf.toIso8601String(),
      'currency': currency,
      'transactionCount': transactionCount,
      'totalSpent': totalSpent,
      'dailyAverage': dailyAverage,
      'categoryTrends': categoryTrends
          .map(
            (c) => {
              'categoryId': c.categoryId,
              'category': c.categoryName,
              'total': c.total,
              'count': c.transactionCount,
              'sharePercent': c.sharePercent,
            },
          )
          .toList(),
      'repeatMerchants': repeatMerchants
          .map(
            (m) => {
              'merchant': m.merchant,
              'total': m.total,
              'count': m.count,
            },
          )
          .toList(),
    };
  }
}

/// Aggregates trailing 14-day expense transactions into structured summaries and
/// AI prompt inputs without exposing internal account identifiers (AIO-50).
class PurchaseInsightsAggregator {
  static const int defaultWindowDays = 14;

  static double _round2(double value) => (value * 100).roundToDouble() / 100;

  static String _sanitizeLabel(String raw, String fallback) {
    final cleaned =
        raw.replaceAll(RegExp(r'[\r\n\t<>]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.isEmpty) return fallback;
    return cleaned.length > 60 ? cleaned.substring(0, 60) : cleaned;
  }

  /// Summarizes expense transactions within `[now - windowDays, now]`.
  static PurchaseWindowSummary aggregate(
    Iterable<TransactionRecord> transactions, {
    DateTime? now,
    int windowDays = defaultWindowDays,
  }) {
    final effectiveDays = windowDays > 0 ? windowDays : defaultWindowDays;
    final currentTime = now ?? DateTime.now();
    final cutoff = currentTime.subtract(Duration(days: effectiveDays));

    final categoryTotals = <String, double>{};
    final categoryCounts = <String, int>{};
    final merchantDisplay = <String, String>{};
    final merchantTotals = <String, double>{};
    final merchantCounts = <String, int>{};

    var totalSpent = 0.0;
    var txCount = 0;

    for (final tx in transactions) {
      if (!tx.isExpense || !tx.amount.isFinite || tx.amount <= 0) continue;
      if (tx.date.isBefore(cutoff) || tx.date.isAfter(currentTime)) continue;

      txCount += 1;
      totalSpent = _round2(totalSpent + tx.amount);

      categoryTotals[tx.categoryId] = _round2((categoryTotals[tx.categoryId] ?? 0) + tx.amount);
      categoryCounts[tx.categoryId] = (categoryCounts[tx.categoryId] ?? 0) + 1;

      final catName = CategoryItem.getById(tx.categoryId).name;
      final merchant = _sanitizeLabel(tx.title, catName);
      final key = merchant.toLowerCase();
      merchantDisplay.putIfAbsent(key, () => merchant);
      merchantTotals[key] = _round2((merchantTotals[key] ?? 0) + tx.amount);
      merchantCounts[key] = (merchantCounts[key] ?? 0) + 1;
    }

    final trends = categoryTotals.entries.map((entry) {
      final total = entry.value;
      final share = totalSpent > 0 ? ((total / totalSpent) * 1000).round() / 10 : 0.0;
      return CategoryTrend(
        categoryId: entry.key,
        categoryName: CategoryItem.getById(entry.key).name,
        total: total,
        transactionCount: categoryCounts[entry.key] ?? 0,
        sharePercent: share,
      );
    }).toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    final merchants = merchantTotals.keys.map((key) {
      return MerchantFrequency(
        merchant: merchantDisplay[key]!,
        total: merchantTotals[key]!,
        count: merchantCounts[key]!,
      );
    }).toList()
      ..sort((a, b) {
        final countCmp = b.count.compareTo(a.count);
        return countCmp != 0 ? countCmp : b.total.compareTo(a.total);
      });

    final topMerchants = merchants.take(5).toList();
    final repeatMerchants = merchants.where((m) => m.count >= 2).toList();

    return PurchaseWindowSummary(
      windowDays: effectiveDays,
      asOf: currentTime,
      transactionCount: txCount,
      totalSpent: totalSpent,
      dailyAverage: _round2(totalSpent / effectiveDays),
      categoryTrends: trends,
      topMerchants: topMerchants,
      repeatMerchants: repeatMerchants,
    );
  }

  /// Generates a clean prompt string from [summary] for backend LLM analysis.
  static String buildStructuredPrompt(
    PurchaseWindowSummary summary, {
    String currency = 'RM',
  }) {
    final safeCurrency = _sanitizeLabel(currency, 'RM');
    final buffer = StringBuffer()
      ..writeln('Window: Trailing ${summary.windowDays} days')
      ..writeln(
        'Total: $safeCurrency ${summary.totalSpent.toStringAsFixed(2)} (${summary.transactionCount} expenses, avg $safeCurrency ${summary.dailyAverage.toStringAsFixed(2)}/day)',
      )
      ..writeln('Category Breakdown:');

    if (summary.categoryTrends.isEmpty) {
      buffer.writeln('- None');
    } else {
      for (final c in summary.categoryTrends.take(5)) {
        buffer.writeln(
          '- ${c.categoryName}: $safeCurrency ${c.total.toStringAsFixed(2)} (${c.sharePercent}%)',
        );
      }
    }

    if (summary.repeatMerchants.isNotEmpty) {
      buffer.writeln('Repeat Purchases:');
      for (final m in summary.repeatMerchants.take(3)) {
        buffer.writeln('- ${m.merchant}: ${m.count}x ($safeCurrency ${m.total.toStringAsFixed(2)})');
      }
    }

    return buffer.toString().trim();
  }
}
