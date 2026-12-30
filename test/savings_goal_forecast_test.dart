import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/models/savings_goal_forecast.dart';
import 'package:finwise_app/widgets/savings_goal_forecast_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

SavingsGoal _goal({
  double target = 1200,
  double saved = 200,
  DateTime? targetDate,
}) {
  final now = DateTime(2026, 12, 1);
  return SavingsGoal(
    id: 'goal-1',
    userId: 'user-1',
    goalName: 'Laptop Fund',
    targetAmount: target,
    currentSavedAmount: saved,
    targetDate: targetDate ?? DateTime(2027, 6, 1),
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  final refDate = DateTime(2026, 12, 1);

  group('SavingsGoalForecastCalculator', () {
    test('reports completed when goal is already reached', () {
      final result = SavingsGoalForecastCalculator.forecast(
        _goal(target: 1000, saved: 1000),
        contributionAmount: 200,
        now: refDate,
      );
      expect(result.status, ForecastStatus.completed);
      expect(result.periodsRequired, 0);
      expect(result.summaryMessage, contains('already achieved'));
    });

    test('computes on-track monthly forecast accurately', () {
      // Remaining = 1000, contribution = 250/mo -> 4 months -> 1 Apr 2027 (before 1 Jun 2027)
      final result = SavingsGoalForecastCalculator.forecast(
        _goal(target: 1200, saved: 200, targetDate: DateTime(2027, 6, 1)),
        contributionAmount: 250,
        frequency: ContributionFrequency.monthly,
        now: refDate,
      );
      expect(result.status, ForecastStatus.onTrack);
      expect(result.periodsRequired, 4);
      expect(result.estimatedCompletionDate, DateTime(2027, 4, 1));
      expect(result.daysDeltaFromTarget, greaterThan(0));
      expect(result.requiredMonthlyContribution, isNotNull);
    });

    test('computes behind-schedule monthly forecast accurately', () {
      // Remaining = 1000, contribution = 100/mo -> 10 months -> 1 Oct 2027 (after 1 Jun 2027)
      final result = SavingsGoalForecastCalculator.forecast(
        _goal(target: 1200, saved: 200, targetDate: DateTime(2027, 6, 1)),
        contributionAmount: 100,
        frequency: ContributionFrequency.monthly,
        now: refDate,
      );
      expect(result.status, ForecastStatus.behindSchedule);
      expect(result.periodsRequired, 10);
      expect(result.estimatedCompletionDate, DateTime(2027, 10, 1));
      expect(result.daysDeltaFromTarget, lessThan(0));
    });

    test('computes weekly forecast accurately', () {
      // Remaining = 1000, contribution = 100/wk -> 10 weeks -> 70 days
      final result = SavingsGoalForecastCalculator.forecast(
        _goal(target: 1200, saved: 200, targetDate: DateTime(2027, 6, 1)),
        contributionAmount: 100,
        frequency: ContributionFrequency.weekly,
        now: refDate,
      );
      expect(result.status, ForecastStatus.onTrack);
      expect(result.periodsRequired, 10);
      expect(result.estimatedCompletionDate, refDate.add(const Duration(days: 70)));
    });

    test('handles zero, negative, and NaN contributions safely', () {
      for (final amount in [0.0, -50.0, double.nan]) {
        final result = SavingsGoalForecastCalculator.forecast(
          _goal(),
          contributionAmount: amount,
          now: refDate,
        );
        expect(result.status, ForecastStatus.noContribution);
        expect(result.estimatedCompletionDate, isNull);
        expect(result.requiredMonthlyContribution, isNotNull);
      }
    });
  });

  group('SavingsGoalForecastSheet widget', () {
    testWidgets('updates completion estimate on contribution and frequency changes',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SavingsGoalForecastSheet(
              goal: _goal(target: 1200, saved: 200, targetDate: DateTime(2027, 6, 1)),
              referenceDate: refDate,
            ),
          ),
        ),
      );

      // Default RM 250 monthly => 1 Apr 2027 (On Track)
      expect(find.text('1 Apr 2027'), findsOneWidget);
      expect(find.text('On Track'), findsOneWidget);

      // Tap RM 100 preset => 10 months => 1 Oct 2027 (Behind Schedule)
      await tester.tap(find.text('RM 100'));
      await tester.pump();
      expect(find.text('1 Oct 2027'), findsOneWidget);
      expect(find.text('Behind Schedule'), findsOneWidget);

      // Switch to Weekly => 10 weeks => 9 Feb 2027 (On Track)
      await tester.tap(find.text('Weekly'));
      await tester.pump();
      expect(find.text('9 Feb 2027'), findsOneWidget);
      expect(find.text('On Track'), findsOneWidget);
    });
  });
}
