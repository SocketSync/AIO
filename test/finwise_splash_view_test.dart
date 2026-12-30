import 'dart:io';

import 'package:finwise_app/theme/branding_assets.dart';
import 'package:finwise_app/widgets/finwise_splash_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AIO-255: splash screen vector SVG asset exists and contains brand markup', () {
    final file = File('assets/splash/finwise_splash_graphic.svg');
    expect(file.existsSync(), isTrue);

    final content = file.readAsStringSync();
    expect(content, contains('viewBox="0 0 1080 1920"'));
    expect(content, contains(BrandingAssets.appName));
    expect(content, contains(BrandingAssets.tagline));
  });

  testWidgets('AIO-255: FinWiseSplashView renders branding and progress in light and dark themes', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FinWiseSplashView(statusMessage: 'Preparing workspace...'),
      ),
    );

    expect(find.text(BrandingAssets.appName), findsOneWidget);
    expect(find.text(BrandingAssets.tagline), findsOneWidget);
    expect(find.text('Preparing workspace...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const FinWiseSplashView(showProgress: false),
      ),
    );

    expect(find.text(BrandingAssets.appName), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
