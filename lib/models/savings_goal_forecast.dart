import 'savings_goal.dart';

enum ContributionFrequency { weekly, monthly }

enum ForecastStatus {
  completed,
  onTrack,
  behindSchedule,
  noContribution,
}

class SavingsGoalForecastResult {
  final ForecastStatus status;
  final DateTime? estimatedCompletionDate;
  final int? periodsRequired;
  final int? daysDeltaFromTarget;
  final double? requiredMonthlyContribution;
  final String summaryMessage;

  const SavingsGoalForecastResult({
    required this.status,
    required this.summaryMessage,
    this.estimatedCompletionDate,
    this.periodsRequired,
    this.daysDeltaFromTarget,
    this.requiredMonthlyContribution,
  });
}

class SavingsGoalForecastCalculator {
  static SavingsGoalForecastResult forecast(
    SavingsGoal goal, {
    required double contributionAmount,
    ContributionFrequency frequency = ContributionFrequency.monthly,
    DateTime? now,
  }) {
    final reference = _dateOnly(now ?? DateTime.now());
    final targetDate = _dateOnly(goal.targetDate);
    final remaining = goal.remainingAmount;

    if (goal.isCompleted || remaining <= 0) {
      return SavingsGoalForecastResult(
        status: ForecastStatus.completed,
        estimatedCompletionDate: reference,
        periodsRequired: 0,
        daysDeltaFromTarget: targetDate.difference(reference).inDays,
        requiredMonthlyContribution: 0,
        summaryMessage: 'Goal already achieved!',
      );
    }

    final daysRemaining = targetDate.difference(reference).inDays;
    final double? requiredMonthly = daysRemaining > 0
        ? remaining / (daysRemaining / 30.0).clamp(1.0 / 30.0, double.infinity)
        : null;

    if (!contributionAmount.isFinite || contributionAmount <= 0) {
      return SavingsGoalForecastResult(
        status: ForecastStatus.noContribution,
        requiredMonthlyContribution: requiredMonthly,
        summaryMessage: requiredMonthly != null
            ? 'Enter a recurring contribution. Saving RM ${requiredMonthly.toStringAsFixed(2)}/month meets your target date.'
            : 'Enter a recurring contribution amount to estimate your completion date.',
      );
    }

    final periods = (remaining / contributionAmount).ceil();
    final DateTime estimatedDate = frequency == ContributionFrequency.weekly
        ? reference.add(Duration(days: periods * 7))
        : _addMonthsClamped(reference, periods);

    // Positive => finishes early (days before target); negative => late.
    final daysDelta = targetDate.difference(estimatedDate).inDays;
    final isOnTrack = daysDelta >= 0;
    final unit = frequency == ContributionFrequency.weekly
        ? (periods == 1 ? 'week' : 'weeks')
        : (periods == 1 ? 'month' : 'months');

    final String message;
    if (isOnTrack) {
      message = daysDelta == 0
          ? 'On track to finish right on your target date (~$periods $unit).'
          : 'On track to finish $daysDelta day${daysDelta == 1 ? '' : 's'} early (~$periods $unit).';
    } else {
      final lateDays = -daysDelta;
      message =
          'Projected $lateDays day${lateDays == 1 ? '' : 's'} after target (~$periods $unit).';
    }

    return SavingsGoalForecastResult(
      status: isOnTrack ? ForecastStatus.onTrack : ForecastStatus.behindSchedule,
      estimatedCompletionDate: estimatedDate,
      periodsRequired: periods,
      daysDeltaFromTarget: daysDelta,
      requiredMonthlyContribution: requiredMonthly,
      summaryMessage: message,
    );
  }

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static DateTime _addMonthsClamped(DateTime date, int monthsToAdd) {
    final totalMonths = (date.year * 12) + (date.month - 1) + monthsToAdd;
    final year = totalMonths ~/ 12;
    final month = (totalMonths % 12) + 1;
    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    final day = date.day > lastDayOfMonth ? lastDayOfMonth : date.day;
    return DateTime(year, month, day);
  }
}
