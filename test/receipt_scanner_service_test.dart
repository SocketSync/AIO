import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:finwise_app/services/receipt_scanner_service.dart';

void main() {
  test('AIO-39: ReceiptScannerService validates file size, MIME, PDF fallback, and parses response', () async {
    late Map<String, dynamic> capturedBody;
    final mockClient = MockClient((request) async {
      capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'merchant': 'Village Grocer',
          'amount': 42.80,
          'date': '2026-12-09',
          'category': 'Groceries',
          'receipt_items': [
            {'item_name': 'Milk', 'price': 12.80, 'quantity': 1},
            {'item_name': 'Apples', 'price': 30.00, 'quantity': 1},
          ],
        }),
        200,
      );
    });

    final service = ReceiptScannerService(clientFactory: () => mockClient);

    // 1. Oversized guard (> 7.5 MB)
    final oversized = await service.scanReceiptBytes(
      bytes: Uint8List(ReceiptScannerService.maxRawBytes + 1),
      filename: 'huge.jpg',
      mimeType: 'image/jpeg',
    );
    expect(oversized.success, isFalse);
    expect(oversized.errorMessage, contains('7.5 MB'));

    // 2. Unsupported MIME guard
    final unsupported = await service.scanReceiptBytes(
      bytes: Uint8List.fromList([1, 2, 3]),
      filename: 'script.exe',
      mimeType: 'application/x-msdownload',
    );
    expect(unsupported.success, isFalse);
    expect(unsupported.errorMessage, contains('Unsupported receipt file type'));

    // 3. PDF extension fallback when browser/picker omits MIME
    final pdfOk = await service.scanReceiptBytes(
      bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
      filename: 'receipt.PDF',
      mimeType: '',
    );
    expect(pdfOk.success, isTrue);
    expect(pdfOk.merchant, 'Village Grocer');
    expect(pdfOk.amount, 42.80);
    expect(pdfOk.items.length, 2);
    expect(capturedBody['mimeType'], 'application/pdf');
    expect((capturedBody['imageBase64'] as String).startsWith('data:application/pdf;base64,'), isTrue);
  });

  test('AIO-39: ReceiptScannerService handles timeout and cancellation cleanly', () async {
    final hangingService = ReceiptScannerService(
      timeout: const Duration(milliseconds: 40),
      clientFactory: () => MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        return http.Response('{}', 200);
      }),
    );

    final timedOut = await hangingService.scanReceiptBytes(
      bytes: Uint8List.fromList([1, 2, 3]),
      filename: 'receipt.jpg',
      mimeType: 'image/jpeg',
    );
    expect(timedOut.success, isFalse);
    expect(timedOut.timedOut, isTrue);

    final token = ReceiptScanCancelToken()..cancel();
    final cancelled = await hangingService.scanReceiptBytes(
      bytes: Uint8List.fromList([1, 2, 3]),
      filename: 'receipt.jpg',
      mimeType: 'image/jpeg',
      cancelToken: token,
    );
    expect(cancelled.success, isFalse);
    expect(cancelled.cancelled, isTrue);
  });

  testWidgets('AIO-39: ReceiptScannerScreen supports camera capture, permission error & cancel UI', (tester) async {
    final completer = Completer<http.Response>();
    final pendingService = ReceiptScannerService(
      clientFactory: () => MockClient((_) => completer.future),
    );

    ImageSource? requestedSource;
    bool throwPermissionDenied = true;

    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>(
        create: (_) => TransactionProvider(),
        child: MaterialApp(
          home: ReceiptScannerScreen(
            scannerService: pendingService,
            pickImageOverride: (source) async {
              requestedSource = source;
              if (throwPermissionDenied) {
                throw PlatformException(code: 'camera_access_denied');
              }
              return XFile.fromData(
                Uint8List.fromList([10, 20, 30, 40]),
                name: 'cam_receipt.jpg',
                mimeType: 'image/jpeg',
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Tap Take Photo -> triggers permission-denied guidance
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(requestedSource, ImageSource.camera);
    expect(find.textContaining('Camera permission denied'), findsOneWidget);

    // 2. Upload Image while upload is pending -> Cancel Scan returns cleanly
    throwPermissionDenied = false;
    await tester.tap(find.text('Upload Image'));
    await tester.pump();
    expect(requestedSource, ImageSource.gallery);
    expect(find.text('Cancel Scan'), findsOneWidget);

    await tester.tap(find.text('Cancel Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel Scan'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
