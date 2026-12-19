/// Threshold classification for monthly budget utilization (AIO-197).
enum BudgetHealth {
  healthy,
  warning,
  exceeded,
  unconfigured,
}

/// Snapshot of monthly budget progress, remaining allowance, and daily safe spend
/// (AIO-197).
class BudgetSummary {
  final double budgetLimit;
  final double spentAmount;
  final double utilizationPercent;
  final double remainingAmount;
  final double overspendAmount;
  final double dailySafeSpend;
  final BudgetHealth health;

  const BudgetSummary({
    required this.budgetLimit,
    required this.spentAmount,
    required this.utilizationPercent,
    required this.remainingAmount,
    required this.overspendAmount,
    required this.dailySafeSpend,
    required this.health,
  });

  bool get isOverBudget => health == BudgetHealth.exceeded;
}

/// Computes utilization percentages, warning (`>= 80%`) and exceeded (`>= 100%`)
/// thresholds, remaining allowances, and daily safe spend with zero-budget guards
/// (AIO-197).
class BudgetCalculator {
  static const double warningThresholdPercent = 80.0;
  static const double exceededThresholdPercent = 100.0;

  static double _round2(double value) => (value * 100).roundToDouble() / 100;

  /// Evaluates budget health for [spent] against [budgetLimit] over [daysRemaining].
  static BudgetSummary evaluate({
    required double budgetLimit,
    required double spent,
    int daysRemaining = 1,
    double warningThreshold = warningThresholdPercent,
  }) {
    final safeSpent = (!spent.isFinite || spent < 0) ? 0.0 : _round2(spent);
    final safeDays = daysRemaining < 1 ? 1 : daysRemaining;

    if (!budgetLimit.isFinite || budgetLimit <= 0) {
      return BudgetSummary(
        budgetLimit: 0,
        spentAmount: safeSpent,
        utilizationPercent: 0,
        remainingAmount: 0,
        overspendAmount: safeSpent,
        dailySafeSpend: 0,
        health: BudgetHealth.unconfigured,
      );
    }

    final cleanLimit = _round2(budgetLimit);
    final utilization = _round2((safeSpent / cleanLimit) * 100);
    final rawDiff = _round2(cleanLimit - safeSpent);
    final remaining = rawDiff > 0 ? rawDiff : 0.0;
    final overspend = rawDiff < 0 ? _round2(-rawDiff) : 0.0;
    final dailySafe = _round2(remaining / safeDays);

    final BudgetHealth health;
    if (utilization >= exceededThresholdPercent) {
      health = BudgetHealth.exceeded;
    } else if (utilization >= warningThreshold) {
      health = BudgetHealth.warning;
    } else {
      health = BudgetHealth.healthy;
    }

    return BudgetSummary(
      budgetLimit: cleanLimit,
      spentAmount: safeSpent,
      utilizationPercent: utilization,
      remainingAmount: remaining,
      overspendAmount: overspend,
      dailySafeSpend: dailySafe,
      health: health,
    );
  }
}
