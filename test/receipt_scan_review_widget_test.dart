import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  Widget wrap(ReceiptScannerScreen screen) {
    return ChangeNotifierProvider<TransactionProvider>.value(
      value: TransactionProvider(),
      child: MaterialApp(home: screen),
    );
  }

  testWidgets('AIO-202: Preview state renders parsed receipt details', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(wrap(const ReceiptScannerScreen(initialState: ReceiptScanState.preview)));
    await tester.pumpAndSettle();

    expect(find.text('Campus Bistro Cafeteria'), findsOneWidget);
    expect(find.text('9.50'), findsOneWidget);
    expect(find.text('Extracted Line Items (2)'), findsOneWidget);
    expect(find.text('1x Nasi Campur + Ayam Berempah'), findsOneWidget);
    expect(find.text('1x Teh O Ais Limau'), findsOneWidget);
  });

  testWidgets('AIO-202: Editing state persists updated fields', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(wrap(const ReceiptScannerScreen(initialState: ReceiptScanState.preview)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Edited Merchant');
    await tester.enterText(find.byType(TextFormField).at(1), '12.34');
    await tester.pumpAndSettle();

    expect(find.text('Edited Merchant'), findsOneWidget);
    expect(find.text('12.34'), findsOneWidget);
  });

  testWidgets('AIO-202: Error state shows message and allows retry/back', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(wrap(const ReceiptScannerScreen(
      initialState: ReceiptScanState.error,
      initialErrorMessage: 'OCR failed.',
    )));
    await tester.pumpAndSettle();

    expect(find.text('Receipt Extraction Failed'), findsOneWidget);
    expect(find.text('OCR failed.'), findsOneWidget);
    expect(find.text('Retry Scan'), findsOneWidget);
    expect(find.text('Back to Capture'), findsOneWidget);

    await tester.tap(find.text('Back to Capture'));
    await tester.pumpAndSettle();
    expect(find.text('Ready to scan Receipt'), findsOneWidget);
  });

  testWidgets('AIO-202: Submit validates and returns extracted data', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(wrap(const ReceiptScannerScreen(
      initialState: ReceiptScanState.preview,
      returnExtractedToForm: true,
    )));
    await tester.pumpAndSettle();

    // invalid submit
    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.enterText(find.byType(TextFormField).at(1), '0');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Confirm & Log Expense'));
    await tester.tap(find.text('Confirm & Log Expense'));
    await tester.pumpAndSettle();
    // still on screen
    expect(find.text('Review & Edit Extracted Details'), findsOneWidget);

    // valid submit
    await tester.enterText(find.byType(TextFormField).first, 'Campus Bistro Cafeteria');
    await tester.enterText(find.byType(TextFormField).at(1), '9.50');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Confirm & Log Expense'));
    await tester.tap(find.text('Confirm & Log Expense'));
    await tester.pumpAndSettle();
    // popped
    expect(find.text('Review & Edit Extracted Details'), findsNothing);
  });
}
