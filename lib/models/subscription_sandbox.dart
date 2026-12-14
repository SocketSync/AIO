/// Domain model for a recurring subscription in the 6-month What-If sandbox.
class SimulatedSubscription {
  final String id;
  final String name;
  final double monthlyCost;
  final bool isActive;
  final bool isCustom;

  const SimulatedSubscription({
    required this.id,
    required this.name,
    required this.monthlyCost,
    this.isActive = true,
    this.isCustom = false,
  });

  SimulatedSubscription copyWith({
    String? id,
    String? name,
    double? monthlyCost,
    bool? isActive,
    bool? isCustom,
  }) {
    return SimulatedSubscription(
      id: id ?? this.id,
      name: name ?? this.name,
      monthlyCost: monthlyCost ?? this.monthlyCost,
      isActive: isActive ?? this.isActive,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}

/// Output snapshot produced by [SubscriptionSandboxCalculator].
class SubscriptionSandboxResult {
  final double savingsMonthlyGain;
  final double diningMonthlySaved;
  final double recurringDeduction;
  final double netMonthlyDelta;
  final double total6MoDelta;
  final double simulated6MoTotal;
  final int activeCount;

  const SubscriptionSandboxResult({
    required this.savingsMonthlyGain,
    required this.diningMonthlySaved,
    required this.recurringDeduction,
    required this.netMonthlyDelta,
    required this.total6MoDelta,
    required this.simulated6MoTotal,
    required this.activeCount,
  });

  bool get isPositive => total6MoDelta >= 0;
}

/// Savings-goal projection for a hypothetical monthly contribution.
class GoalSavingsProjection {
  final double projectedAmountAtSixMonths;
  final double progressFractionAtSixMonths;
  final int? monthsToCompletion;
  final DateTime? estimatedCompletionDate;

  const GoalSavingsProjection({
    required this.projectedAmountAtSixMonths,
    required this.progressFractionAtSixMonths,
    required this.monthsToCompletion,
    required this.estimatedCompletionDate,
  });

  static GoalSavingsProjection calculate({
    required double currentSavedAmount,
    required double targetAmount,
    required double monthlyContribution,
    DateTime? startDate,
  }) {
    if (targetAmount <= 0) {
      return const GoalSavingsProjection(
        projectedAmountAtSixMonths: 0,
        progressFractionAtSixMonths: 0,
        monthsToCompletion: null,
        estimatedCompletionDate: null,
      );
    }

    final target = targetAmount;
    final current = currentSavedAmount > 0 ? currentSavedAmount : 0.0;
    final contribution = monthlyContribution > 0 ? monthlyContribution : 0.0;
    final remaining = (target - current).clamp(0.0, double.infinity);
    final months = remaining == 0
        ? 0
        : contribution > 0
            ? (remaining / contribution).ceil()
            : null;
    final start = startDate ?? DateTime.now();
    final completionDate =
        months == null ? null : DateTime(start.year, start.month + months, 1);
    final projectedAmount =
        (current + contribution * 6).clamp(0.0, target).toDouble();

    return GoalSavingsProjection(
      projectedAmountAtSixMonths: projectedAmount,
      progressFractionAtSixMonths:
          target > 0 ? (projectedAmount / target).clamp(0.0, 1.0) : 0.0,
      monthsToCompletion: months,
      estimatedCompletionDate: completionDate,
    );
  }
}

/// Pure calculation & validation engine for the 6-month Subscription Sandbox.
class SubscriptionSandboxCalculator {
  static const double baseline6MoTotal = 3900.0;
  static const double monthlyIncome = 1500.0;
  static const int baselineSavingsPct = 15;
  static const double diningBudget = 480.0;

  static List<SimulatedSubscription> defaultSubscriptions() {
    return const [
      SimulatedSubscription(
        id: 'gym',
        name: 'Gym Sub',
        monthlyCost: 89.0,
        isActive: true,
        isCustom: false,
      ),
      SimulatedSubscription(
        id: 'netflix',
        name: 'Netflix Plan',
        monthlyCost: 29.0,
        isActive: false,
        isCustom: false,
      ),
    ];
  }

  /// Strips unsafe HTML angle brackets and trims whitespace.
  static String sanitizeName(String raw) {
    return raw.replaceAll(RegExp(r'[<>]'), '').trim();
  }

  /// Validates a custom subscription's name and monthly RM cost.
  static String? validateCustomSubscription(String name, String rawCost) {
    final cleaned = sanitizeName(name);
    if (cleaned.isEmpty) {
      return 'Enter a subscription name.';
    }
    if (cleaned.length > 60) {
      return 'Subscription name must be 60 characters or fewer.';
    }
    final parsed = double.tryParse(rawCost.replaceAll(',', '').trim());
    if (parsed == null || parsed <= 0 || parsed > 100000) {
      return 'Enter a valid monthly cost between RM 0.01 and RM 100,000.';
    }
    return null;
  }

  /// Computes 6-month projected savings impact given sliders and active subscriptions.
  static SubscriptionSandboxResult calculate({
    required double savingsPct,
    required double diningCutPct,
    required List<SimulatedSubscription> subscriptions,
  }) {
    final savingsDiffPct = savingsPct - baselineSavingsPct;
    final savingsMonthlyGain = (savingsDiffPct / 100.0) * monthlyIncome;
    final diningMonthlySaved = (diningCutPct / 100.0) * diningBudget;

    var recurringDeduction = 0.0;
    var activeCount = 0;
    for (final sub in subscriptions) {
      if (sub.isActive) {
        recurringDeduction += sub.monthlyCost;
        activeCount++;
      }
    }

    final netMonthlyDelta =
        savingsMonthlyGain + diningMonthlySaved - recurringDeduction;
    final total6MoDelta = netMonthlyDelta * 6.0;
    final simulated6MoTotal =
        (baseline6MoTotal + total6MoDelta).clamp(1000.0, 99999.0);

    return SubscriptionSandboxResult(
      savingsMonthlyGain: savingsMonthlyGain,
      diningMonthlySaved: diningMonthlySaved,
      recurringDeduction: recurringDeduction,
      netMonthlyDelta: netMonthlyDelta,
      total6MoDelta: total6MoDelta,
      simulated6MoTotal: simulated6MoTotal,
      activeCount: activeCount,
    );
  }
}
