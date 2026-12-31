import 'dart:math' as math;
import 'transaction_record.dart';

/// Represents a detected recurring subscription service and its cost footprint.
class DetectedSubscription {
  final String id;
  final String name;
  final double monthlyCost;
  final double annualCost;
  final double fiveYearOpportunityCost;
  final DateTime lastBilledDate;

  const DetectedSubscription({
    required this.id,
    required this.name,
    required this.monthlyCost,
    required this.annualCost,
    required this.fiveYearOpportunityCost,
    required this.lastBilledDate,
  });
}

/// Complete subscription impact analysis snapshot (AIO-229).
class SubscriptionImpactReport {
  final List<DetectedSubscription> subscriptions;
  final double monthlyTotal;
  final double annualTotal;
  final double fiveYearOpportunityCost;
  final double budgetSharePercent;
  final double monthlyBudget;

  const SubscriptionImpactReport({
    required this.subscriptions,
    required this.monthlyTotal,
    required this.annualTotal,
    required this.fiveYearOpportunityCost,
    required this.budgetSharePercent,
    required this.monthlyBudget,
  });

  bool get hasSubscriptions => subscriptions.isNotEmpty;

  /// Computes annual and 5-year savings if the given subscription IDs are cancelled.
  ({double monthlySaved, double annualSaved, double fiveYearSaved})
      simulateCancellation(Set<String> cancelledIds) {
    double monthly = 0;
    double fiveYr = 0;
    for (final s in subscriptions) {
      if (cancelledIds.contains(s.id)) {
        monthly += s.monthlyCost;
        fiveYr += s.fiveYearOpportunityCost;
      }
    }
    return (
      monthlySaved: SubscriptionImpactAnalyzer.round2(monthly),
      annualSaved: SubscriptionImpactAnalyzer.round2(monthly * 12),
      fiveYearSaved: SubscriptionImpactAnalyzer.round2(fiveYr),
    );
  }
}

/// Pure analyzer quantifying recurring subscription impact on budgets & long-term wealth (AIO-229).
class SubscriptionImpactAnalyzer {
  static final RegExp _subscriptionRe = RegExp(
    r'\b(netflix|spotify|icloud|youtube|chatgpt|openai|claude|disney|apple\s*music|apple\s*one|prime\s*video|amazon\s*prime|gym|fitness|anytime|astro|adobe|canva|microsoft\s*365|google\s*one|dropbox|notion|unifi|maxis|celcom|digi|time\s*fibre|coway|cuckoo|subscription|membership|plan)\b',
    caseSensitive: false,
  );

  static double round2(double value) => (value * 100).round() / 100.0;

  /// Future value of a monthly deposit over [years] at [annualYield] compounded monthly.
  static double compoundedOpportunityCost(
    double monthlyCost, {
    int years = 5,
    double annualYield = 0.04,
  }) {
    if (monthlyCost <= 0 || years <= 0) return 0;
    final months = years * 12;
    if (annualYield <= 0) return round2(monthlyCost * months);
    final r = annualYield / 12.0;
    final fv = monthlyCost * ((math.pow(1 + r, months) - 1) / r);
    return round2(fv);
  }

  static String _normalizeKey(String raw) {
    return TransactionRecord.stripAccountTag(raw)
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static SubscriptionImpactReport analyze(
    List<TransactionRecord> transactions, {
    double monthlyBudget = 2500.0,
    double annualYield = 0.04,
  }) {
    final expenses = transactions
        .where((t) => t.isExpense && t.isLiquidLedgerTransaction && t.amount > 0)
        .toList();

    final grouped = <String, List<TransactionRecord>>{};
    for (final tx in expenses) {
      if (!_subscriptionRe.hasMatch(tx.title)) continue;
      final key = _normalizeKey(tx.title);
      if (key.isEmpty) continue;
      grouped.putIfAbsent(key, () => <TransactionRecord>[]).add(tx);
    }

    final subs = <DetectedSubscription>[];
    for (final entry in grouped.entries) {
      final rows = entry.value..sort((a, b) => a.date.compareTo(b.date));
      final latest = rows.last;
      final months = rows
          .map((r) => '${r.date.year}-${r.date.month.toString().padLeft(2, '0')}')
          .toSet();
      final total = rows.fold<double>(0, (s, r) => s + r.amount);
      final monthly = round2(total / math.max(1, months.length));
      final title = TransactionRecord.stripAccountTag(latest.title).trim();

      subs.add(
        DetectedSubscription(
          id: entry.key,
          name: title.isEmpty ? 'Subscription' : title,
          monthlyCost: monthly,
          annualCost: round2(monthly * 12),
          fiveYearOpportunityCost: compoundedOpportunityCost(
            monthly,
            years: 5,
            annualYield: annualYield,
          ),
          lastBilledDate: latest.date,
        ),
      );
    }

    subs.sort((a, b) => b.monthlyCost.compareTo(a.monthlyCost));

    final monthlyTotal = round2(
      subs.fold<double>(0, (s, item) => s + item.monthlyCost),
    );
    final annualTotal = round2(monthlyTotal * 12);
    final fiveYrTotal = compoundedOpportunityCost(
      monthlyTotal,
      years: 5,
      annualYield: annualYield,
    );
    final safeBudget = monthlyBudget > 0 ? monthlyBudget : 2500.0;
    final budgetShare = round2(((monthlyTotal / safeBudget) * 100).clamp(0.0, 100.0));

    return SubscriptionImpactReport(
      subscriptions: subs,
      monthlyTotal: monthlyTotal,
      annualTotal: annualTotal,
      fiveYearOpportunityCost: fiveYrTotal,
      budgetSharePercent: budgetShare,
      monthlyBudget: safeBudget,
    );
  }
}
