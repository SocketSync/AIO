import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/models/savings_goal.dart';

void main() {
  SavingsGoal createGoal({
    required double target,
    required double saved,
  }) {
    final now = DateTime(2026, 1, 1);
    return SavingsGoal(
      id: 'goal',
      userId: 'user',
      goalName: 'Emergency fund',
      targetAmount: target,
      currentSavedAmount: saved,
      targetDate: now.add(const Duration(days: 30)),
      createdAt: now,
      updatedAt: now,
    );
  }

  test('AIO-110: progress, remaining balance, and invalid targets are safe',
      () {
    final halfFunded = createGoal(target: 1000, saved: 500);
    expect(halfFunded.completionPercentage, 50);
    expect(halfFunded.progressFraction, 0.5);
    expect(halfFunded.remainingAmount, 500);

    final overfunded = createGoal(target: 1000, saved: 1200);
    expect(overfunded.completionPercentage, 100);
    expect(overfunded.remainingAmount, 0);

    final invalidTarget = createGoal(target: 0, saved: 500);
    expect(invalidTarget.completionPercentage, 0);
    expect(invalidTarget.progressFraction, 0);
    expect(invalidTarget.remainingAmount, 0);
    expect(invalidTarget.isCompleted, isFalse);
  });
}
