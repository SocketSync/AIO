import 'package:finwise_app/widgets/web_camera_viewfinder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-187: WebCameraViewfinder', () {
    test('selects responsive aspect ratio for desktop web vs compact mobile widths', () {
      expect(WebCameraViewfinder.aspectRatioForWidth(360), closeTo(0.75, 0.001));
      expect(WebCameraViewfinder.aspectRatioForWidth(600), closeTo(4 / 3, 0.001));
      expect(WebCameraViewfinder.aspectRatioForWidth(1024), closeTo(4 / 3, 0.001));
    });

    testWidgets('renders desktop 4:3 frame without overflow and fires control callbacks',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      var captured = false;
      var uploaded = false;
      var flashToggled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SingleChildScrollView(
                child: WebCameraViewfinder(
                  onCapture: () => captured = true,
                  onUploadFile: () => uploaded = true,
                  onToggleFlash: () => flashToggled = true,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Align receipt inside the frame'), findsOneWidget);
      expect(find.text('4:3 Desktop Frame'), findsOneWidget);

      await tester.tap(find.text('Capture'));
      await tester.tap(find.byTooltip('Upload receipt image'));
      await tester.tap(find.byTooltip('Enable flash'));

      expect(captured, isTrue);
      expect(uploaded, isTrue);
      expect(flashToggled, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders compact viewport cleanly and disables capture while scanning',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(380, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      var captured = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WebCameraViewfinder(
                isScanning: true,
                onCapture: () => captured = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Scanning receipt...'), findsOneWidget);
      expect(find.text('4:3 Desktop Frame'), findsNothing);

      await tester.tap(find.text('Capture'));
      expect(captured, isFalse);
      expect(tester.takeException(), isNull);
    });
  });
}
