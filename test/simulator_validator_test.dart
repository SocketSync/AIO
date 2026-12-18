import 'package:finwise_app/utils/simulator_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-179: SimulatorValidator', () {
    test('accepts valid simulator inputs within bounds', () {
      final errors = SimulatorValidator.validateScenario(
        incomeAdjustment: '500',
        expenseChangePercent: '-20',
        goalTarget: '10000',
        timeframeMonths: '12',
        customMonthlyCost: '45.50',
      );
      expect(errors, isEmpty);
    });

    test('validates income adjustment bounds and non-numeric values', () {
      expect(SimulatorValidator.validateIncomeAdjustment(''), isNotNull);
      expect(SimulatorValidator.validateIncomeAdjustment('abc'), isNotNull);
      expect(SimulatorValidator.validateIncomeAdjustment('-150000'), isNotNull);
      expect(SimulatorValidator.validateIncomeAdjustment('2000000'), isNotNull);
      expect(SimulatorValidator.validateIncomeAdjustment('0'), isNull);
    });

    test('validates expense percentage change, goal target, and timeframe', () {
      expect(SimulatorValidator.validateExpenseChangePercent('-95'), isNotNull);
      expect(SimulatorValidator.validateExpenseChangePercent('250'), isNotNull);
      expect(SimulatorValidator.validateExpenseChangePercent('15'), isNull);

      expect(SimulatorValidator.validateGoalTarget('0'), isNotNull);
      expect(SimulatorValidator.validateGoalTarget('-500'), isNotNull);
      expect(SimulatorValidator.validateGoalTarget('200000000'), isNotNull);
      expect(SimulatorValidator.validateGoalTarget('5000'), isNull);

      expect(SimulatorValidator.validateTimeframeMonths('0'), isNotNull);
      expect(SimulatorValidator.validateTimeframeMonths('12.5'), isNotNull);
      expect(SimulatorValidator.validateTimeframeMonths('121'), isNotNull);
      expect(SimulatorValidator.validateTimeframeMonths('24'), isNull);
    });

    test('validates optional custom monthly cost and rejects negative amounts', () {
      expect(SimulatorValidator.validateCustomMonthlyCost(''), isNull);
      expect(SimulatorValidator.validateCustomMonthlyCost('-10'), isNotNull);
      expect(SimulatorValidator.validateCustomMonthlyCost('NaN'), isNotNull);
      expect(SimulatorValidator.validateCustomMonthlyCost('89.90'), isNull);

      final errors = SimulatorValidator.validateScenario(
        incomeAdjustment: 'bad',
        expenseChangePercent: '300',
        goalTarget: '0',
        timeframeMonths: '0',
        customMonthlyCost: '-5',
      );
      expect(errors.keys, hasLength(5));
    });
  });
}
