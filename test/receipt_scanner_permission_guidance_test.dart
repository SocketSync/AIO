import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:finwise_app/widgets/scanner_permission_guidance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AIO-166: Receipt scanner permission guidance', () {
    test('classifyCameraPermissionError maps platform errors accurately', () {
      expect(
        classifyCameraPermissionError('PlatformException(camera_access_denied)'),
        ScannerPermissionStatus.denied,
      );
      expect(
        classifyCameraPermissionError('Permission permanently denied in settings'),
        ScannerPermissionStatus.permanentlyDenied,
      );
      expect(
        classifyCameraPermissionError('NotFoundError: no available camera'),
        ScannerPermissionStatus.cameraUnavailable,
      );
    });

    testWidgets('renders guidance for denied & permanentlyDenied states and supports upload fallback',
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
              initialPermissionStatus:
                  ScannerPermissionStatus.permanentlyDenied,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Camera Permission Blocked in Settings'),
        findsOneWidget,
      );
      expect(find.text('Try Camera Again'), findsOneWidget);
      expect(find.text('Upload Receipt Instead'), findsOneWidget);

      // Open Permission Help dialog from AppBar
      await tester.tap(find.byTooltip('Camera & Permission Help'));
      await tester.pumpAndSettle();
      expect(find.text('Camera & Storage Permissions'), findsOneWidget);
      await tester.tap(find.text('Got It'));
      await tester.pumpAndSettle();

      // Upload fallback triggers scan -> preview
      await tester.tap(find.text('Upload Receipt Instead'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      expect(find.text('Review & Edit Extracted Details'), findsOneWidget);
    });
  });
}
