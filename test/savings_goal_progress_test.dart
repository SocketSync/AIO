import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/models/savings_goal.dart';

SavingsGoal _goal({
  required double targetAmount,
  required double currentSavedAmount,
}) {
  return SavingsGoal(
    id: 'g1',
    userId: 'u1',
    goalName: 'Test goal',
    targetAmount: targetAmount,
    currentSavedAmount: currentSavedAmount,
    targetDate: DateTime(2027, 1, 1),
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );
}

void main() {
  group('SavingsGoal progress - zero', () {
    test('current 0 / target 1000 -> ratio 0.0, remaining 1000, not completed', () {
      final goal = _goal(targetAmount: 1000, currentSavedAmount: 0);

      expect(goal.progressFraction, 0.0);
      expect(goal.completionPercentage, 0.0);
      expect(goal.remainingAmount, 1000);
      expect(goal.isCompleted, isFalse);
    });
  });

  group('SavingsGoal progress - partial', () {
    test('integer 250 / 1000 -> ratio 0.25, remaining 750', () {
      final goal = _goal(targetAmount: 1000, currentSavedAmount: 250);

      expect(goal.progressFraction, 0.25);
      expect(goal.completionPercentage, 25);
      expect(goal.remainingAmount, 750);
      expect(goal.isCompleted, isFalse);
    });

    test('decimal 333.33 / 1000 -> floating-point tolerance', () {
      final goal = _goal(targetAmount: 1000, currentSavedAmount: 333.33);

      expect(goal.progressFraction, closeTo(0.3333, 0.0001));
      expect(goal.completionPercentage, closeTo(33.33, 0.01));
      expect(goal.remainingAmount, closeTo(666.67, 0.01));
      expect(goal.isCompleted, isFalse);
    });
  });

  group('SavingsGoal progress - complete and over-funded', () {
    test('exact 1000 / 1000 -> ratio 1.0, remaining 0, completed', () {
      final goal = _goal(targetAmount: 1000, currentSavedAmount: 1000);

      expect(goal.progressFraction, 1.0);
      expect(goal.completionPercentage, 100);
      expect(goal.remainingAmount, 0);
      expect(goal.isCompleted, isTrue);
    });

    test('over-funded 1200 / 1000 -> ratio clamped 1.0, remaining 0, completed', () {
      final goal = _goal(targetAmount: 1000, currentSavedAmount: 1200);

      expect(goal.progressFraction, 1.0);
      expect(goal.completionPercentage, 100);
      expect(goal.remainingAmount, 0);
      expect(goal.isCompleted, isTrue);
    });
  });

  group('SavingsGoal progress - invalid inputs', () {
    test('zero target 100 / 0 -> no crash, ratio 0', () {
      final goal = _goal(targetAmount: 0, currentSavedAmount: 100);

      expect(goal.progressFraction, 0.0);
      expect(goal.completionPercentage, 0.0);
      expect(goal.remainingAmount, 0);
    });

    test('zero target 0 / 0 -> no crash, ratio 0', () {
      final goal = _goal(targetAmount: 0, currentSavedAmount: 0);

      expect(goal.progressFraction, 0.0);
      expect(goal.completionPercentage, 0.0);
      expect(goal.remainingAmount, 0);
      expect(goal.isCompleted, isTrue);
    });

    test('negative current -50 / 1000 -> no crash, ratio floored at 0', () {
      final goal = _goal(targetAmount: 1000, currentSavedAmount: -50);

      expect(goal.progressFraction, 0.0);
      expect(goal.completionPercentage, 0.0);
      expect(goal.remainingAmount, 1050);
    });

    test('negative target 100 / -500 -> no crash, ratio 0', () {
      final goal = _goal(targetAmount: -500, currentSavedAmount: 100);

      expect(goal.progressFraction, 0.0);
      expect(goal.completionPercentage, 0.0);
      expect(goal.remainingAmount, 0);
    });

    test('NaN current -> no crash, clamped to 0', () {
      final goal = SavingsGoal(
        id: 'g1',
        userId: 'u1',
        goalName: 'Test goal',
        targetAmount: 1000,
        currentSavedAmount: double.nan,
        targetDate: DateTime(2027, 1, 1),
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      expect(goal.progressFraction, 0.0);
      expect(goal.completionPercentage, 0.0);
      expect(goal.remainingAmount, 0);
      expect(goal.isCompleted, isFalse);
    });

    test('Infinity current -> no crash, clamped to 0', () {
      final goal = SavingsGoal(
        id: 'g1',
        userId: 'u1',
        goalName: 'Test goal',
        targetAmount: 1000,
        currentSavedAmount: double.infinity,
        targetDate: DateTime(2027, 1, 1),
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      expect(goal.progressFraction, 0.0);
      expect(goal.completionPercentage, 0.0);
      expect(goal.remainingAmount, 0);
      expect(goal.isCompleted, isTrue);
    });
  });
}
