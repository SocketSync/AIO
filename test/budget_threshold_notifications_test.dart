import 'package:finwise_app/models/budget_threshold_alert.dart';
import 'package:finwise_app/widgets/budget_threshold_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BudgetThresholdEvaluator', () {
    test('returns no alerts when spending is below threshold', () {
      final alerts = BudgetThresholdEvaluator.evaluate(
        totalSpent: 1200,
        monthlyBudget: 2000,
        warningThresholdPercent: 80,
      );
      expect(alerts, isEmpty);
    });

    test('returns approaching alert between threshold and 100%', () {
      final alerts = BudgetThresholdEvaluator.evaluate(
        totalSpent: 1700,
        monthlyBudget: 2000,
        warningThresholdPercent: 80,
      );
      expect(alerts.length, 1);
      expect(alerts.first.level, BudgetAlertLevel.approaching);
      expect(alerts.first.usagePercent, closeTo(85.0, 0.01));
      expect(alerts.first.message, contains('RM 300.00 left'));
    });

    test('returns exceeded alert when spending reaches or exceeds 100%', () {
      final alerts = BudgetThresholdEvaluator.evaluate(
        totalSpent: 2250,
        monthlyBudget: 2000,
        warningThresholdPercent: 80,
      );
      expect(alerts.length, 1);
      expect(alerts.first.level, BudgetAlertLevel.exceeded);
      expect(alerts.first.usagePercent, closeTo(112.5, 0.01));
      expect(alerts.first.message, contains('exceeded by RM 250.00'));
    });

    test('supports custom warning threshold and orders exceeded before approaching', () {
      final alerts = BudgetThresholdEvaluator.evaluate(
        totalSpent: 1720, // 86%
        monthlyBudget: 2000,
        categorySpent: {'Food & Dining': 540, 'Transport': 170},
        categoryLimits: {'Food & Dining': 500, 'Transport': 200},
        warningThresholdPercent: 85,
      );
      expect(alerts.length, 3);
      expect(alerts[0].label, 'Food & Dining');
      expect(alerts[0].level, BudgetAlertLevel.exceeded);
      expect(alerts[1].label, 'Monthly Budget');
      expect(alerts[2].label, 'Transport');
    });

    test('ignores zero, negative, or non-finite budget limits safely', () {
      expect(
        BudgetThresholdEvaluator.evaluate(
          totalSpent: 500,
          monthlyBudget: 0,
        ),
        isEmpty,
      );
      expect(
        BudgetThresholdEvaluator.evaluate(
          totalSpent: 500,
          monthlyBudget: -100,
        ),
        isEmpty,
      );
      expect(
        BudgetThresholdEvaluator.evaluate(
          totalSpent: double.nan,
          monthlyBudget: 1000,
        ),
        isEmpty,
      );
    });
  });

  group('BudgetThresholdBanner widget', () {
    testWidgets('hides when alerts list is empty', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BudgetThresholdBanner(alerts: []),
          ),
        ),
      );
      expect(find.byType(Container), findsNothing);
    });

    testWidgets('renders approaching warning and supports dismiss', (tester) async {
      var dismissed = false;
      final alerts = BudgetThresholdEvaluator.evaluate(
        totalSpent: 1700,
        monthlyBudget: 2000,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BudgetThresholdBanner(
              alerts: alerts,
              onDismiss: () => dismissed = true,
            ),
          ),
        ),
      );

      expect(find.text('Approaching Budget Threshold'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.textContaining('RM 300.00 left'), findsOneWidget);

      await tester.tap(find.byTooltip('Dismiss notification'));
      expect(dismissed, isTrue);
    });

    testWidgets('renders exceeded alert banner with exact overage', (tester) async {
      final alerts = BudgetThresholdEvaluator.evaluate(
        totalSpent: 2300,
        monthlyBudget: 2000,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BudgetThresholdBanner(alerts: alerts),
          ),
        ),
      );

      expect(find.text('Budget Exceeded Alert'), findsOneWidget);
      expect(find.text('115%'), findsOneWidget);
      expect(find.textContaining('exceeded by RM 300.00'), findsOneWidget);
    });
  });
}
