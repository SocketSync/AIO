import 'package:finwise_app/utils/budget_calculations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-197: BudgetCalculator', () {
    test('computes healthy utilization, remaining allowance, and daily safe spend', () {
      final summary = BudgetCalculator.evaluate(
        budgetLimit: 2500.00,
        spent: 1000.00,
        daysRemaining: 15,
      );

      expect(summary.health, BudgetHealth.healthy);
      expect(summary.utilizationPercent, 40.0);
      expect(summary.remainingAmount, 1500.0);
      expect(summary.overspendAmount, 0.0);
      expect(summary.dailySafeSpend, 100.0);
      expect(summary.isOverBudget, isFalse);
    });

    test('triggers warning threshold at >= 80% and below 100%', () {
      final summary = BudgetCalculator.evaluate(
        budgetLimit: 2000.00,
        spent: 1600.00,
        daysRemaining: 5,
      );

      expect(summary.health, BudgetHealth.warning);
      expect(summary.utilizationPercent, 80.0);
      expect(summary.remainingAmount, 400.0);
      expect(summary.overspendAmount, 0.0);
      expect(summary.dailySafeSpend, 80.0);
    });

    test('triggers exceeded state at 100% and computes overspend amount above limit', () {
      final exactLimit = BudgetCalculator.evaluate(
        budgetLimit: 1500.0,
        spent: 1500.0,
        daysRemaining: 3,
      );
      expect(exactLimit.health, BudgetHealth.exceeded);
      expect(exactLimit.utilizationPercent, 100.0);
      expect(exactLimit.remainingAmount, 0.0);
      expect(exactLimit.overspendAmount, 0.0);
      expect(exactLimit.dailySafeSpend, 0.0);

      final overLimit = BudgetCalculator.evaluate(
        budgetLimit: 1500.0,
        spent: 1850.50,
        daysRemaining: 3,
      );
      expect(overLimit.health, BudgetHealth.exceeded);
      expect(overLimit.isOverBudget, isTrue);
      expect(overLimit.remainingAmount, 0.0);
      expect(overLimit.overspendAmount, 350.50);
      expect(overLimit.utilizationPercent, 123.37);
    });

    test('handles zero, negative, NaN budgets and non-positive day counts safely', () {
      final zeroBudget = BudgetCalculator.evaluate(
        budgetLimit: 0.0,
        spent: 120.0,
        daysRemaining: 0,
      );
      expect(zeroBudget.health, BudgetHealth.unconfigured);
      expect(zeroBudget.utilizationPercent, 0.0);
      expect(zeroBudget.remainingAmount, 0.0);
      expect(zeroBudget.overspendAmount, 120.0);
      expect(zeroBudget.dailySafeSpend, 0.0);

      final nanInputs = BudgetCalculator.evaluate(
        budgetLimit: double.nan,
        spent: double.negativeInfinity,
        daysRemaining: -5,
      );
      expect(nanInputs.health, BudgetHealth.unconfigured);
      expect(nanInputs.spentAmount, 0.0);
      expect(nanInputs.dailySafeSpend, 0.0);
    });
  });
}
