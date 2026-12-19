import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:finwise_app/utils/receipt_total_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AIO-171: Receipt total vs line items validation', () {
    test('ReceiptTotalValidator classifies noItems, matched, minorRoundingDifference, and mismatch', () {
      expect(
        ReceiptTotalValidator.validate(declaredTotal: 10.0, items: const []).status,
        ReceiptTotalValidationStatus.noItems,
      );

      final matched = ReceiptTotalValidator.validate(
        declaredTotal: 224.00,
        items: const [
          {'item_name': 'Sneakers', 'price': 199.00, 'quantity': 1},
          {'item_name': 'Toothpaste', 'price': 12.50, 'quantity': 2},
        ],
      );
      expect(matched.status, ReceiptTotalValidationStatus.matched);
      expect(matched.itemsSubtotal, 224.00);
      expect(matched.hasDiscrepancy, isFalse);

      final rounding = ReceiptTotalValidator.validate(
        declaredTotal: 10.05,
        items: const [
          {'item_name': 'Coffee', 'price': 10.00, 'quantity': 1},
        ],
      );
      expect(
        rounding.status,
        ReceiptTotalValidationStatus.minorRoundingDifference,
      );
      expect(rounding.hasDiscrepancy, isTrue);

      final mismatch = ReceiptTotalValidator.validate(
        declaredTotal: 30.00,
        items: const [
          {'item_name': 'Coffee', 'price': 10.00, 'quantity': 2},
        ],
      );
      expect(mismatch.status, ReceiptTotalValidationStatus.mismatch);
      expect(mismatch.difference, 10.00);
      expect(mismatch.message, contains('RM 20.00'));
    });

    testWidgets('ReceiptScannerScreen updates validation live and syncs subtotal on one-tap fix',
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

      // Default preset Campus Bistro: 7.50 + 2.00 = 9.50 -> matched
      expect(
        find.byKey(const Key('receipt_total_validation_banner')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('use_items_subtotal_btn')), findsNothing);

      // Remove one item (2.00) -> subtotal 7.50 vs declared 9.50 -> mismatch
      await tester.tap(find.byTooltip('Remove item').last);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('use_items_subtotal_btn')), findsOneWidget);
      await tester.tap(find.byKey(const Key('use_items_subtotal_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('use_items_subtotal_btn')), findsNothing);
      expect(find.text('7.50'), findsOneWidget);
    });
  });
}
