import 'package:finwise_app/widgets/insights_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-173: InsightsEmptyState', () {
    testWidgets('displays remaining transaction count and progress text',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InsightsEmptyState(
              currentCount: 1,
              minimumRequired: 3,
              onAddTransaction: () {},
            ),
          ),
        ),
      );

      expect(find.text('Unlock Your AI Spending Insights'), findsOneWidget);
      expect(find.textContaining('Add 2 more recent expenses'), findsOneWidget);
      expect(find.text('1 of 3 transactions recorded'), findsOneWidget);
      expect(find.text('Add Transaction'), findsOneWidget);
    });

    testWidgets('invokes primary and optional receipt scan callbacks on tap',
        (WidgetTester tester) async {
      var addTapped = false;
      var scanTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InsightsEmptyState(
              currentCount: 2,
              minimumRequired: 3,
              onAddTransaction: () => addTapped = true,
              onScanReceipt: () => scanTapped = true,
            ),
          ),
        ),
      );

      expect(find.textContaining('Add 1 more recent expense'), findsOneWidget);

      await tester.tap(find.text('Add Transaction'));
      await tester.tap(find.text('Scan Receipt'));
      expect(addTapped, isTrue);
      expect(scanTapped, isTrue);
    });

    testWidgets('clamps negative or overflowing counts gracefully',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InsightsEmptyState(
              currentCount: 5,
              minimumRequired: 3,
              onAddTransaction: () {},
            ),
          ),
        ),
      );

      expect(find.text('3 of 3 transactions recorded'), findsOneWidget);
      expect(
        find.text('You have enough recent expenses ready for AI analysis.'),
        findsOneWidget,
      );
    });
  });
}
