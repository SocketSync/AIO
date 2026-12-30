import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/widgets/savings_scenario_comparison_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

SavingsGoal _goal({
  required double target,
  required double current,
  String name = 'Emergency Fund',
}) {
  final now = DateTime(2026, 12, 27);
  return SavingsGoal(
    id: 'g_1',
    userId: 'u_scen',
    goalName: name,
    targetAmount: target,
    currentSavedAmount: current,
    targetDate: DateTime(2027, 12, 27),
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('AIO-227: SavingsScenarioCalculator', () {
    test('calculates months to goal and months saved accurately', () {
      final result = SavingsScenarioCalculator.compare(
        goal: _goal(target: 6000, current: 1200),
        baselineMonthly: 400,
        boostedMonthly: 600,
        startDate: DateTime(2026, 12, 1),
      );

      expect(result.isAlreadyCompleted, isFalse);
      expect(result.baseline.monthsToGoal, 12);
      expect(result.boosted.monthsToGoal, 8);
      expect(result.monthsSaved, 4);
      expect(result.boosted.projectedCompletionDate, DateTime(2027, 8, 1));
    });

    test('handles already completed goal and zero baseline deposit safely', () {
      final completed = SavingsScenarioCalculator.compare(
        goal: _goal(target: 2000, current: 2500),
        baselineMonthly: 200,
        boostedMonthly: 400,
      );
      expect(completed.isAlreadyCompleted, isTrue);
      expect(completed.baseline.monthsToGoal, 0);
      expect(completed.monthsSaved, 0);

      final stalled = SavingsScenarioCalculator.compare(
        goal: _goal(target: 1000, current: 0),
        baselineMonthly: 0,
        boostedMonthly: 250,
      );
      expect(stalled.baseline.monthsToGoal, -1);
      expect(stalled.boosted.monthsToGoal, 4);
      expect(stalled.monthsSaved, 0);
    });
  });

  group('AIO-227: SavingsScenarioComparisonCard widget', () {
    testWidgets('displays both plans and Saves X months badge', (tester) async {
      final comparison = SavingsScenarioCalculator.compare(
        goal: _goal(target: 6000, current: 1200, name: 'Japan Trip'),
        baselineMonthly: 400,
        boostedMonthly: 600,
        startDate: DateTime(2026, 12, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SavingsScenarioComparisonCard(comparison: comparison),
          ),
        ),
      );

      expect(find.text('Japan Trip'), findsOneWidget);
      expect(find.text('Saves 4 months'), findsOneWidget);
      expect(find.text('Baseline Plan'), findsOneWidget);
      expect(find.text('Boosted Plan'), findsOneWidget);
      expect(find.text('RM 400/mo'), findsOneWidget);
      expect(find.text('RM 600/mo'), findsOneWidget);
    });

    testWidgets('displays Goal Completed badge when goal is already funded', (tester) async {
      final comparison = SavingsScenarioCalculator.compare(
        goal: _goal(target: 1000, current: 1000, name: 'Laptop'),
        baselineMonthly: 100,
        boostedMonthly: 200,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SavingsScenarioComparisonCard(comparison: comparison),
          ),
        ),
      );

      expect(find.text('Goal Completed'), findsOneWidget);
    });
  });
}
