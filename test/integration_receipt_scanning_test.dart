import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AIO-207: Receipt scanning integration flow', () {
    testWidgets('scans sample receipt, edits extracted items, and resets cleanly on retake',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final txProvider = TransactionProvider();
      addTearDown(txProvider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: txProvider,
          child: const MaterialApp(
            home: ReceiptScannerScreen(),
          ),
        ),
      );

      // 1. Capture state ready
      expect(find.text('Smart Receipt AI'), findsOneWidget);
      expect(find.text('Ready to scan Receipt'), findsOneWidget);

      // 2. Trigger extraction -> transitions through scanning indicator to editable preview
      await tester.tap(find.text('Try Sample Receipt Extraction'));
      await tester.pump();
      expect(find.text('Extracting merchant & line items...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Review & Edit Extracted Details'), findsOneWidget);
      expect(find.text('Campus Bistro Cafeteria'), findsOneWidget);
      expect(find.text('Extracted Line Items (2)'), findsOneWidget);

      // 3. Remove an extracted item and verify item count updates
      await tester.tap(find.byTooltip('Remove item').first);
      await tester.pumpAndSettle();
      expect(find.text('Extracted Line Items (1)'), findsOneWidget);

      // 4. Retake resets to idle capture view
      await tester.ensureVisible(find.text('Retake / Scan Another Receipt'));
      await tester.tap(find.text('Retake / Scan Another Receipt'));
      await tester.pumpAndSettle();
      expect(find.text('Ready to scan Receipt'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('handles scan error state and recovers via Back to Capture',
        (WidgetTester tester) async {
      final txProvider = TransactionProvider();
      addTearDown(txProvider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: txProvider,
          child: const MaterialApp(
            home: ReceiptScannerScreen(
              initialState: ReceiptScanState.error,
              initialErrorMessage: 'Unable to parse blurry receipt image.',
            ),
          ),
        ),
      );

      expect(find.text('Receipt Extraction Failed'), findsOneWidget);
      expect(find.text('Unable to parse blurry receipt image.'), findsOneWidget);
      expect(find.text('Retry Scan'), findsOneWidget);

      await tester.tap(find.text('Back to Capture'));
      await tester.pumpAndSettle();
      expect(find.text('Ready to scan Receipt'), findsOneWidget);
    });
  });
}
