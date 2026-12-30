enum BudgetAlertLevel { safe, approaching, exceeded }

class BudgetThresholdAlert {
  final String label;
  final double spent;
  final double limit;
  final double warningThresholdPercent;
  final BudgetAlertLevel level;
  final String message;

  const BudgetThresholdAlert({
    required this.label,
    required this.spent,
    required this.limit,
    required this.warningThresholdPercent,
    required this.level,
    required this.message,
  });

  double get usagePercent =>
      limit > 0 && spent.isFinite ? (spent / limit) * 100.0 : 0.0;

  double get deltaAmount => spent - limit;

  bool get isExceeded => level == BudgetAlertLevel.exceeded;
  bool get isApproaching => level == BudgetAlertLevel.approaching;
}

class BudgetThresholdEvaluator {
  static const double defaultWarningThresholdPercent = 80.0;

  /// Evaluates overall monthly budget and optional category budgets against
  /// [warningThresholdPercent] (clamped to 1..99). Returns only active
  /// warnings/breaches sorted with exceeded alerts first, then highest usage.
  static List<BudgetThresholdAlert> evaluate({
    required double totalSpent,
    required double monthlyBudget,
    Map<String, double> categorySpent = const {},
    Map<String, double> categoryLimits = const {},
    double warningThresholdPercent = defaultWarningThresholdPercent,
    String currency = 'RM',
  }) {
    final threshold = warningThresholdPercent.isFinite
        ? warningThresholdPercent.clamp(1.0, 99.0)
        : defaultWarningThresholdPercent;

    final alerts = <BudgetThresholdAlert>[];

    final overallAlert = _evaluateSingle(
      label: 'Monthly Budget',
      spent: totalSpent,
      limit: monthlyBudget,
      threshold: threshold,
      currency: currency,
    );
    if (overallAlert != null) {
      alerts.add(overallAlert);
    }

    for (final entry in categoryLimits.entries) {
      final limit = entry.value;
      final spent = categorySpent[entry.key] ?? 0.0;
      final alert = _evaluateSingle(
        label: entry.key,
        spent: spent,
        limit: limit,
        threshold: threshold,
        currency: currency,
      );
      if (alert != null) {
        alerts.add(alert);
      }
    }

    alerts.sort((a, b) {
      if (a.level != b.level) {
        return a.level == BudgetAlertLevel.exceeded ? -1 : 1;
      }
      return b.usagePercent.compareTo(a.usagePercent);
    });

    return alerts;
  }

  static BudgetThresholdAlert? _evaluateSingle({
    required String label,
    required double spent,
    required double limit,
    required double threshold,
    required String currency,
  }) {
    if (!limit.isFinite || limit <= 0 || !spent.isFinite || spent < 0) {
      return null;
    }

    final usage = (spent / limit) * 100.0;
    if (usage >= 100.0) {
      final overBy = spent - limit;
      return BudgetThresholdAlert(
        label: label,
        spent: spent,
        limit: limit,
        warningThresholdPercent: threshold,
        level: BudgetAlertLevel.exceeded,
        message: overBy > 0
            ? '$label exceeded by $currency ${overBy.toStringAsFixed(2)} (${usage.toStringAsFixed(0)}% used).'
            : '$label limit reached (100% used).',
      );
    }

    if (usage >= threshold) {
      final left = limit - spent;
      return BudgetThresholdAlert(
        label: label,
        spent: spent,
        limit: limit,
        warningThresholdPercent: threshold,
        level: BudgetAlertLevel.approaching,
        message:
            '$label is at ${usage.toStringAsFixed(0)}% — $currency ${left.toStringAsFixed(2)} left before hitting your limit.',
      );
    }

    return null;
  }
}
