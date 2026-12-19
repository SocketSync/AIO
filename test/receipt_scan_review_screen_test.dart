import 'package:finwise_app/screens/receipt_scan_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-165: ReceiptScanReviewScreen', () {
    testWidgets('renders prefilled receipt details, edits item inline, adds/removes items, and confirms',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      ReceiptScanReviewData? confirmedPayload;

      await tester.pumpWidget(
        MaterialApp(
          home: ReceiptScanReviewScreen(
            initialData: ReceiptScanReviewData(
              merchant: 'Village Grocer',
              amount: 25.00,
              date: DateTime(2026, 6, 10),
              categoryId: 'groceries',
              engineLabel: 'gemini-2.5-flash',
              items: const [
                {'item_name': 'Milk', 'quantity': 2, 'price': 8.50, 'category': 'Groceries'},
                {'item_name': 'Bread', 'quantity': 1, 'price': 8.00, 'category': 'Groceries'},
              ],
            ),
            onConfirm: (data) async {
              confirmedPayload = data;
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Receipt Review'), findsOneWidget);
      expect(find.text('gemini-2.5-flash'), findsOneWidget);
      expect(find.text('Extracted Line Items (2)'), findsOneWidget);
      expect(find.text('RM 25.00'), findsOneWidget);

      // Edit first item inline
      await tester.tap(find.byTooltip('Edit item').first);
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const Key('line_item_name_field')), 'Oat Milk');
      await tester.enterText(
          find.byKey(const Key('line_item_price_field')), '12.00');
      await tester.tap(find.byKey(const Key('line_item_save_btn')));
      await tester.pumpAndSettle();

      expect(find.text('2x Oat Milk'), findsOneWidget);
      expect(find.text('RM 32.00'), findsOneWidget);

      // Remove second item
      await tester.tap(find.byTooltip('Remove item').last);
      await tester.pumpAndSettle();
      expect(find.text('Extracted Line Items (1)'), findsOneWidget);

      // Update merchant & confirm
      await tester.enterText(
          find.byKey(const Key('review_merchant_field')), 'Jaya Grocer');
      await tester.enterText(
          find.byKey(const Key('review_amount_field')), '24.00');
      await tester.ensureVisible(find.text('Confirm & Log Expense'));
      await tester.tap(find.text('Confirm & Log Expense'));
      await tester.pumpAndSettle();

      expect(confirmedPayload, isNotNull);
      expect(confirmedPayload!.merchant, 'Jaya Grocer');
      expect(confirmedPayload!.amount, 24.00);
      expect(confirmedPayload!.items, hasLength(1));
    });

    testWidgets('shows validation snackbar when merchant is empty or amount is non-positive',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ReceiptScanReviewScreen(
            initialData: ReceiptScanReviewData(
              merchant: '',
              amount: 0.0,
              date: DateTime(2026, 6, 10),
              categoryId: 'food_dining',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Confirm & Log Expense'));
      await tester.tap(find.text('Confirm & Log Expense'));
      await tester.pumpAndSettle();

      expect(
        find.text('Please provide a valid merchant name and positive amount.'),
        findsOneWidget,
      );
    });
  });
}
