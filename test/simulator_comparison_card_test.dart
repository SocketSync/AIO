import 'package:finwise_app/widgets/simulator_comparison_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-180: SimulatorComparisonCard & ScenarioMetrics', () {
    test('computes positive, negative, and zero baseline deltas accurately', () {
      const positive = ScenarioMetrics(baselineSavings: 4000, projectedSavings: 5200);
      expect(positive.delta, 1200);
      expect(positive.percentageChange, 30);

      const negative = ScenarioMetrics(baselineSavings: 4000, projectedSavings: 3000);
      expect(negative.delta, -1000);
      expect(negative.percentageChange, -25);

      const zeroBase = ScenarioMetrics(baselineSavings: 0, projectedSavings: 600);
      expect(zeroBase.delta, 600);
      expect(zeroBase.percentageChange, 100);
    });

    testWidgets('renders baseline, projected, delta pill, and runway details',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SimulatorComparisonCard(
              metrics: ScenarioMetrics(
                baselineSavings: 5000,
                projectedSavings: 6500,
                baselineRunwayMonths: 2.0,
                projectedRunwayMonths: 3.1,
                horizonMonths: 12,
                currency: 'RM',
              ),
            ),
          ),
        ),
      );

      expect(find.text('12-Month Scenario Comparison'), findsOneWidget);
      expect(find.text('+RM 1500 (+30%)'), findsOneWidget);
      expect(find.text('RM 5000'), findsOneWidget);
      expect(find.text('RM 6500'), findsOneWidget);
      expect(find.text('2.0 mo runway'), findsOneWidget);
      expect(find.text('3.1 mo runway'), findsOneWidget);
    });

    testWidgets('renders negative and neutral delta states without overflow',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SimulatorComparisonCard(
              metrics: ScenarioMetrics(
                baselineSavings: 2000,
                projectedSavings: 1500,
                horizonMonths: 6,
                currency: 'USD',
              ),
            ),
          ),
        ),
      );

      expect(find.text('6-Month Scenario Comparison'), findsOneWidget);
      expect(find.text('-USD 500 (-25%)'), findsOneWidget);
      expect(find.text('USD 2000'), findsOneWidget);
      expect(find.text('USD 1500'), findsOneWidget);
    });
  });
}
