import 'dart:io';

import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AIO-215: Android camera permissions verification', () {
    test('AndroidManifest.xml declares CAMERA permission and optional hardware features', () {
      final manifestFile = File('android/app/src/main/AndroidManifest.xml');
      expect(manifestFile.existsSync(), isTrue);

      final xml = manifestFile.readAsStringSync();
      expect(
        xml,
        contains('<uses-permission android:name="android.permission.CAMERA"/>'),
      );
      expect(
        xml,
        contains(
          '<uses-feature android:name="android.hardware.camera" android:required="false"/>',
        ),
      );
      expect(
        xml,
        contains(
          '<uses-feature android:name="android.hardware.camera.autofocus" android:required="false"/>',
        ),
      );
    });

    testWidgets('ReceiptScannerScreen provides Upload Receipt fallback alongside Take Photo',
        (WidgetTester tester) async {
      final txProvider = TransactionProvider();
      addTearDown(txProvider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: txProvider,
          child: const MaterialApp(home: ReceiptScannerScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Take Photo'), findsOneWidget);
      expect(find.text('Upload Receipt'), findsOneWidget);
    });

    testWidgets('permission denial error state offers Retry Scan and Back to Capture recovery',
        (WidgetTester tester) async {
      final txProvider = TransactionProvider();
      addTearDown(txProvider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: txProvider,
          child: const MaterialApp(
            home: ReceiptScannerScreen(
              initialState: ReceiptScanState.error,
              initialErrorMessage:
                  'Camera permission denied. Enable Camera in Android Settings or upload a receipt image.',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Receipt Extraction Failed'), findsOneWidget);
      expect(find.textContaining('Camera permission denied'), findsOneWidget);
      expect(find.text('Retry Scan'), findsOneWidget);
      expect(find.text('Back to Capture'), findsOneWidget);

      await tester.tap(find.text('Back to Capture'));
      await tester.pumpAndSettle();
      expect(find.text('Ready to scan Receipt'), findsOneWidget);
      expect(find.text('Upload Receipt'), findsOneWidget);
    });
  });
}
