import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('AIO-113: ReceiptScannerScreen renders idle, scanning, editable preview, and retake reset',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final txProvider = TransactionProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>.value(
        value: txProvider,
        child: const MaterialApp(
          home: ReceiptScannerScreen(),
        ),
      ),
    );

    // Idle state
    expect(find.text('Smart Receipt AI'), findsOneWidget);
    expect(find.text('Ready to scan Receipt'), findsOneWidget);
    expect(find.text('Take Photo'), findsOneWidget);
    expect(find.text('Upload Receipt'), findsOneWidget);

    // Trigger sample extraction -> scanning -> preview
    await tester.tap(find.text('Try Sample Receipt Extraction'));
    await tester.pump();
    expect(find.text('Extracting merchant & line items...'), findsOneWidget);
    expect(find.text('Cancel Scan'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    // Editable preview state
    expect(find.text('Review & Edit Extracted Details'), findsOneWidget);
    expect(find.text('Campus Bistro Cafeteria'), findsOneWidget);
    expect(find.text('Extracted Line Items (2)'), findsOneWidget);

    // Remove one extracted item
    await tester.tap(find.byTooltip('Remove item').first);
    await tester.pumpAndSettle();
    expect(find.text('Extracted Line Items (1)'), findsOneWidget);

    // Retake resets back to idle capture state without popping screen
    await tester.ensureVisible(find.text('Retake / Scan Another Receipt'));
    await tester.tap(find.text('Retake / Scan Another Receipt'));
    await tester.pumpAndSettle();
    expect(find.text('Ready to scan Receipt'), findsOneWidget);
  });

  testWidgets('AIO-113: ReceiptScannerScreen error state renders Retry and Back to Capture',
      (WidgetTester tester) async {
    final txProvider = TransactionProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>.value(
        value: txProvider,
        child: const MaterialApp(
          home: ReceiptScannerScreen(
            initialState: ReceiptScanState.error,
            initialErrorMessage: 'Network timeout while scanning.',
          ),
        ),
      ),
    );

    expect(find.text('Receipt Extraction Failed'), findsOneWidget);
    expect(find.text('Network timeout while scanning.'), findsOneWidget);
    expect(find.text('Retry Scan'), findsOneWidget);
    expect(find.text('Back to Capture'), findsOneWidget);

    await tester.tap(find.text('Back to Capture'));
    await tester.pumpAndSettle();
    expect(find.text('Ready to scan Receipt'), findsOneWidget);
  });
}
