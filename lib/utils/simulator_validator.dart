/// Validates financial scenario simulator inputs against numeric bounds and
/// returns concise, user-friendly inline validation messages (AIO-179).
class SimulatorValidator {
  static const double minIncomeAdjustment = -100000;
  static const double maxIncomeAdjustment = 1000000;
  static const double minExpenseChangePercent = -90;
  static const double maxExpenseChangePercent = 200;
  static const double maxGoalTarget = 100000000;
  static const double maxCustomMonthlyCost = 1000000;
  static const int minTimeframeMonths = 1;
  static const int maxTimeframeMonths = 120;

  /// Validates monthly income adjustment (`-100,000` to `1,000,000`).
  static String? validateIncomeAdjustment(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter a monthly income adjustment (use 0 for no change).';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Income adjustment must be a valid number.';
    }
    if (parsed < minIncomeAdjustment || parsed > maxIncomeAdjustment) {
      return 'Income adjustment must be between -100,000 and 1,000,000.';
    }
    return null;
  }

  /// Validates percentage expense reduction or increase (`-90%` to `+200%`).
  static String? validateExpenseChangePercent(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter an expense change percentage.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Expense change percentage must be numeric.';
    }
    if (parsed < minExpenseChangePercent || parsed > maxExpenseChangePercent) {
      return 'Expense change must be between -90% and +200%.';
    }
    return null;
  }

  /// Validates positive savings goal target (`> 0` and `<= 100,000,000`).
  static String? validateGoalTarget(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Savings goal target is required.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid numeric goal target.';
    }
    if (parsed <= 0) {
      return 'Savings goal target must be greater than 0.';
    }
    if (parsed > maxGoalTarget) {
      return 'Savings goal target cannot exceed 100,000,000.';
    }
    return null;
  }

  /// Validates simulation timeframe horizon in whole months (`1` to `120`).
  static String? validateTimeframeMonths(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Timeframe in months is required.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Timeframe must be a whole number of months.';
    }
    if (parsed < minTimeframeMonths || parsed > maxTimeframeMonths) {
      return 'Timeframe must be between 1 and 120 months.';
    }
    return null;
  }

  /// Validates non-negative custom recurring subscription cost (`0` to `1,000,000`).
  static String? validateCustomMonthlyCost(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return null;
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Custom monthly cost must be numeric.';
    }
    if (parsed < 0) {
      return 'Custom monthly cost cannot be negative.';
    }
    if (parsed > maxCustomMonthlyCost) {
      return 'Custom monthly cost cannot exceed 1,000,000.';
    }
    return null;
  }

  /// Runs all field validators and returns a map of `{fieldKey: errorMessage}`
  /// containing only invalid fields.
  static Map<String, String> validateScenario({
    required String incomeAdjustment,
    required String expenseChangePercent,
    required String goalTarget,
    required String timeframeMonths,
    String customMonthlyCost = '0',
  }) {
    final errors = <String, String>{};
    final checks = <String, String?>{
      'incomeAdjustment': validateIncomeAdjustment(incomeAdjustment),
      'expenseChangePercent': validateExpenseChangePercent(expenseChangePercent),
      'goalTarget': validateGoalTarget(goalTarget),
      'timeframeMonths': validateTimeframeMonths(timeframeMonths),
      'customMonthlyCost': validateCustomMonthlyCost(customMonthlyCost),
    };
    checks.forEach((key, value) {
      if (value != null) errors[key] = value;
    });
    return errors;
  }
}
