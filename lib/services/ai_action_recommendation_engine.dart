import '../models/savings_goal.dart';
import '../models/transaction_record.dart';

/// Priority tier for actionable financial recommendations (AIO-231).
enum RecommendationPriority {
  high,
  medium,
  low,
}

/// Structured AI action recommendation with quantified monthly savings impact.
class AiActionRecommendation {
  final String id;
  final String title;
  final String rationale;
  final double estimatedMonthlySavings;
  final RecommendationPriority priority;

  const AiActionRecommendation({
    required this.id,
    required this.title,
    required this.rationale,
    required this.estimatedMonthlySavings,
    required this.priority,
  });
}

/// Deterministic recommendation engine producing prioritized spending & savings
/// actions from live transactions, budget limits, and goals (AIO-231).
class AiActionRecommendationEngine {
  static double _round2(double v) => (v * 100).roundToDouble() / 100;

  static int _priorityWeight(RecommendationPriority priority) {
    switch (priority) {
      case RecommendationPriority.high:
        return 0;
      case RecommendationPriority.medium:
        return 1;
      case RecommendationPriority.low:
        return 2;
    }
  }

  /// Generates prioritized action recommendations sorted by urgency & savings.
  static List<AiActionRecommendation> generate({
    required List<TransactionRecord> transactions,
    required double monthlyBudget,
    required List<SavingsGoal> goals,
    String currency = 'RM',
  }) {
    final expenses = transactions
        .where((tx) => tx.isExpense && tx.amount.isFinite && tx.amount > 0)
        .toList();
    final totalSpent = _round2(expenses.fold(0.0, (sum, tx) => sum + tx.amount));
    final recommendations = <AiActionRecommendation>[];

    // 1. Budget overrun trimming recommendation
    if (monthlyBudget.isFinite && monthlyBudget > 0 && totalSpent > monthlyBudget) {
      final overrun = _round2(totalSpent - monthlyBudget);
      recommendations.add(
        AiActionRecommendation(
          id: 'budget_overrun_trim',
          title: 'Trim spend back within monthly budget',
          rationale:
              'Current expenses ($currency ${totalSpent.toStringAsFixed(2)}) exceed your $currency ${monthlyBudget.toStringAsFixed(2)} budget by $currency ${overrun.toStringAsFixed(2)}.',
          estimatedMonthlySavings: overrun,
          priority: RecommendationPriority.high,
        ),
      );
    }

    // 2. Top discretionary category 15% cap
    final catTotals = <String, double>{};
    final merchantCounts = <String, ({String label, int count, double total})>{};
    for (final tx in expenses) {
      catTotals[tx.categoryId] = _round2((catTotals[tx.categoryId] ?? 0.0) + tx.amount);
      final key = tx.title.trim().toLowerCase();
      final prev = merchantCounts[key];
      merchantCounts[key] = (
        label: prev?.label ?? tx.title.trim(),
        count: (prev?.count ?? 0) + 1,
        total: _round2((prev?.total ?? 0.0) + tx.amount),
      );
    }

    if (catTotals.isNotEmpty) {
      final sortedCats = catTotals.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final topCat = sortedCats.first;
      if (topCat.value >= 100.0) {
        final targetSave = _round2(topCat.value * 0.15);
        recommendations.add(
          AiActionRecommendation(
            id: 'cap_top_category_${topCat.key}',
            title: 'Apply a 15% cap to ${topCat.key}',
            rationale:
                '${topCat.key} is your highest expense category ($currency ${topCat.value.toStringAsFixed(2)}). Trimming 15% frees $currency ${targetSave.toStringAsFixed(2)}/month.',
            estimatedMonthlySavings: targetSave,
            priority: RecommendationPriority.medium,
          ),
        );
      }
    }

    // 3. Repeat merchant consolidation
    final repeats = merchantCounts.values.where((m) => m.count >= 3).toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    if (repeats.isNotEmpty) {
      final topRepeat = repeats.first;
      final bundleSave = _round2(topRepeat.total * 0.20);
      recommendations.add(
        AiActionRecommendation(
          id: 'consolidate_repeat_merchant',
          title: 'Reduce frequent ${topRepeat.label} visits',
          rationale:
              '${topRepeat.label} appeared ${topRepeat.count} times totaling $currency ${topRepeat.total.toStringAsFixed(2)}. Skipping 1 in 5 purchases saves ~$currency ${bundleSave.toStringAsFixed(2)}.',
          estimatedMonthlySavings: bundleSave,
          priority: RecommendationPriority.medium,
        ),
      );
    }

    // 4. Underfunded savings goal allocation
    final activeGoals = goals.where((g) => g.remainingAmount > 0).toList()
      ..sort((a, b) => a.targetDate.compareTo(b.targetDate));
    if (activeGoals.isNotEmpty) {
      final nextGoal = activeGoals.first;
      final monthlyBoost = _round2((nextGoal.remainingAmount / 6).clamp(50.0, 500.0));
      recommendations.add(
        AiActionRecommendation(
          id: 'fund_goal_${nextGoal.id}',
          title: 'Boost "${nextGoal.goalName}" allocation',
          rationale:
              '${nextGoal.goalName} still needs $currency ${nextGoal.remainingAmount.toStringAsFixed(2)}. Auto-saving $currency ${monthlyBoost.toStringAsFixed(2)}/month keeps it on track.',
          estimatedMonthlySavings: monthlyBoost,
          priority: RecommendationPriority.low,
        ),
      );
    }

    recommendations.sort((a, b) {
      final pri = _priorityWeight(a.priority).compareTo(_priorityWeight(b.priority));
      if (pri != 0) return pri;
      return b.estimatedMonthlySavings.compareTo(a.estimatedMonthlySavings);
    });

    return recommendations;
  }
}
