import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:finwise_app/widgets/receipt_scan_retry_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AIO-169: Receipt scan retry UI', () {
    test('classifyReceiptScanError categorizes timeout, network, rate limit, and blurry errors', () {
      expect(
        classifyReceiptScanError('Network timeout while scanning.'),
        ReceiptScanFailureReason.timeout,
      );
      expect(
        classifyReceiptScanError('No internet connection available'),
        ReceiptScanFailureReason.networkError,
      );
      expect(
        classifyReceiptScanError('Gemini API rate limit 429'),
        ReceiptScanFailureReason.rateLimited,
      );
      expect(
        classifyReceiptScanError('Blurry image could not be parsed'),
        ReceiptScanFailureReason.unreadableImage,
      );
    });

    testWidgets('ReceiptScanRetryPanel enforces cooldown countdown and triggers callbacks',
        (WidgetTester tester) async {
      int retries = 0;
      int manual = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReceiptScanRetryPanel(
              reason: ReceiptScanFailureReason.rateLimited,
              retryAttempts: 1,
              cooldownSeconds: 2,
              onRetry: () => retries++,
              onBackToCapture: () {},
              onEnterManually: () => manual++,
            ),
          ),
        ),
      );

      expect(find.text('AI Busy / Rate Limited'), findsOneWidget);
      expect(find.text('Attempt 2 of 3'), findsOneWidget);
      expect(find.text('Retry in 2s'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Retry Scan'), findsOneWidget);

      await tester.tap(find.text('Retry Scan'));
      expect(retries, 1);

      await tester.tap(find.text('Enter Manually'));
      expect(manual, 1);
    });

    testWidgets('ReceiptScannerScreen error state recovers via Retry Scan and Enter Manually',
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
            home: ReceiptScannerScreen(
              initialState: ReceiptScanState.error,
              initialErrorMessage: 'Network timeout while scanning.',
              initialRetryAttempts: 2,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Request Timed Out'), findsOneWidget);
      expect(find.text('Attempt 3 of 3'), findsOneWidget);

      await tester.tap(find.text('Enter Manually'));
      await tester.pumpAndSettle();
      expect(find.text('Review & Edit Extracted Details'), findsOneWidget);
    });
  });
}
