import 'package:finwise_app/models/receipt_extraction_confidence.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AIO-168: AI receipt extraction confidence feedback', () {
    test('ReceiptConfidenceAnalyzer scores high, medium (demo fallback), and low extractions', () {
      final high = ReceiptConfidenceAnalyzer.evaluate(
        merchant: 'Village Grocer',
        amount: 24.50,
        date: DateTime.now(),
        categoryId: 'groceries',
        items: const [
          {'item_name': 'Milk', 'price': 12.25, 'quantity': 2},
        ],
      );
      expect(high.overallLevel, ConfidenceLevel.high);
      expect(high.headline, 'High Confidence');
      expect(high.percentage, greaterThanOrEqualTo(85));

      final demoFallback = ReceiptConfidenceAnalyzer.evaluate(
        merchant: 'Village Grocer',
        amount: 24.50,
        date: DateTime.now(),
        categoryId: 'groceries',
        items: const [
          {'item_name': 'Milk', 'price': 12.25, 'quantity': 2},
        ],
        isDemoFallback: true,
      );
      expect(demoFallback.overallLevel, ConfidenceLevel.medium);

      final low = ReceiptConfidenceAnalyzer.evaluate(
        merchant: '',
        amount: 0.0,
        date: DateTime.now(),
        categoryId: 'other',
        items: const [],
      );
      expect(low.overallLevel, ConfidenceLevel.low);
      expect(low.headline, 'Low Confidence — Please Verify');
    });

    testWidgets('ReceiptConfidenceBanner expands field details and updates live inside ReceiptScannerScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final txProvider = TransactionProvider();
      addTearDown(txProvider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: txProvider,
          child: const MaterialApp(
            home: ReceiptScannerScreen(initialState: ReceiptScanState.preview),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('receipt_confidence_banner')), findsOneWidget);
      expect(find.text('High Confidence'), findsOneWidget);

      await tester.tap(find.byKey(const Key('confidence_details_toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Merchant: '), findsOneWidget);
      expect(find.text('Total: '), findsOneWidget);
    });
  });
}
