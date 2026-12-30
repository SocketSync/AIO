import '../models/transaction_record.dart';

/// Category of unusual spending signal flagged by [UnusualSpendingDetector].
enum AnomalyType {
  categorySpike,
  duplicateCharge,
  largeSingleExpense,
}

/// Structured anomaly alert attached to an expense transaction (AIO-224).
class SpendingAnomaly {
  final AnomalyType type;
  final TransactionRecord transaction;
  final String reason;
  final double? baselineAmount;
  final double? ratioToBaseline;

  const SpendingAnomaly({
    required this.type,
    required this.transaction,
    required this.reason,
    this.baselineAmount,
    this.ratioToBaseline,
  });
}

/// Detects unusual spending spikes, duplicate same-day charges, and unusually
/// large single expenses across a transaction ledger (AIO-224).
class UnusualSpendingDetector {
  static double _round2(double v) => (v * 100).roundToDouble() / 100;

  static double _median(List<double> values) {
    if (values.isEmpty) return 0.0;
    final sorted = List<double>.from(values)..sort();
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid];
    return _round2((sorted[mid - 1] + sorted[mid]) / 2);
  }

  /// Analyzes [records] and returns detected anomalies ordered newest-first.
  ///
  /// - Income rows and zero/non-finite expenses are ignored.
  /// - `categorySpike` triggers when a category has at least 3 expense entries
  ///   and a transaction exceeds `spikeMultiplier * median` (and meets
  ///   [minimumOutlierAmount]).
  /// - `duplicateCharge` triggers when two or more expenses share the same
  ///   calendar day, normalized title, and exact rounded amount.
  static List<SpendingAnomaly> detect(
    List<TransactionRecord> records, {
    double spikeMultiplier = 2.0,
    double minimumOutlierAmount = 50.0,
    double largeExpenseThreshold = 500.0,
  }) {
    final expenses = records
        .where((tx) => tx.isExpense && tx.amount.isFinite && tx.amount > 0)
        .toList();
    if (expenses.isEmpty) return const [];

    final anomalies = <SpendingAnomaly>[];

    // 1. Group by category for baseline median comparisons
    final byCategory = <String, List<TransactionRecord>>{};
    for (final tx in expenses) {
      byCategory.putIfAbsent(tx.categoryId, () => []).add(tx);
    }

    final spikedIds = <String>{};
    for (final entry in byCategory.entries) {
      final catTxs = entry.value;
      if (catTxs.length >= 4) {
        for (final tx in catTxs) {
          final peers = catTxs
              .where((other) => other.id != tx.id)
              .map((other) => other.amount)
              .toList();
          if (peers.length < 3) continue;
          final baseline = _median(peers);
          if (baseline <= 0) continue;
          final ratio = _round2(tx.amount / baseline);
          if (tx.amount >= minimumOutlierAmount && ratio >= spikeMultiplier) {
            spikedIds.add(tx.id);
            anomalies.add(
              SpendingAnomaly(
                type: AnomalyType.categorySpike,
                transaction: tx,
                baselineAmount: baseline,
                ratioToBaseline: ratio,
                reason:
                    '${tx.title} is ${ratio.toStringAsFixed(1)}x your typical ${entry.key} spend (${baseline.toStringAsFixed(2)}).',
              ),
            );
          }
        }
      }
    }

    // 2. Flag same-day duplicate charges (same date, normalized title, amount)
    final seenChargeKeys = <String, TransactionRecord>{};
    for (final tx in expenses) {
      final dateKey =
          '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}-${tx.date.day.toString().padLeft(2, '0')}';
      final normalizedTitle = tx.title.trim().toLowerCase();
      final amountKey = _round2(tx.amount).toStringAsFixed(2);
      final sig = '$dateKey|$normalizedTitle|$amountKey';

      if (seenChargeKeys.containsKey(sig)) {
        anomalies.add(
          SpendingAnomaly(
            type: AnomalyType.duplicateCharge,
            transaction: tx,
            baselineAmount: tx.amount,
            ratioToBaseline: 1.0,
            reason:
                'Possible duplicate charge: "${tx.title}" ($amountKey) appears multiple times on $dateKey.',
          ),
        );
      } else {
        seenChargeKeys[sig] = tx;
      }
    }

    // 3. Flag standalone large single expenses not already flagged as category spikes
    for (final tx in expenses) {
      if (!spikedIds.contains(tx.id) && tx.amount >= largeExpenseThreshold) {
        anomalies.add(
          SpendingAnomaly(
            type: AnomalyType.largeSingleExpense,
            transaction: tx,
            baselineAmount: largeExpenseThreshold,
            ratioToBaseline: _round2(tx.amount / largeExpenseThreshold),
            reason:
                'Large single expense of ${tx.amount.toStringAsFixed(2)} exceeds alert threshold ${largeExpenseThreshold.toStringAsFixed(2)}.',
          ),
        );
      }
    }

    anomalies.sort((a, b) => b.transaction.date.compareTo(a.transaction.date));
    return anomalies;
  }
}
