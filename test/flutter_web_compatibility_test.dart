import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:finwise_app/main.dart';
import 'package:finwise_app/providers/profile_provider.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/insights_screen.dart';
import 'package:finwise_app/screens/main_navigation_shell.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/theme/app_theme.dart';
import 'package:finwise_app/widgets/responsive_page_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AIO-216: Flutter web browser compatibility', () {
    test('web/index.html and web/manifest.json preserve Flutter bootstrap and valid PWA metadata', () {
      final indexHtml = File('web/index.html').readAsStringSync();
      expect(indexHtml, contains('<base href="\$FLUTTER_BASE_HREF">'));
      expect(indexHtml, contains('flutter_bootstrap.js'));
      expect(indexHtml, contains('name="viewport"'));
      expect(indexHtml, contains('FinWise'));

      final manifestJson = File('web/manifest.json').readAsStringSync();
      final decoded = jsonDecode(manifestJson) as Map<String, dynamic>;
      expect(decoded['name'], isNotEmpty);
      expect(decoded['display'], 'standalone');
      expect(decoded['icons'], isA<List>());
      expect((decoded['icons'] as List), isNotEmpty);
    });

    test('FinWiseScrollBehavior supports mouse, trackpad, touch, and stylus pointer drag', () {
      const behavior = FinWiseScrollBehavior();
      expect(
        behavior.dragDevices,
        containsAll([
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
        ]),
      );
    });

    testWidgets('desktop browser viewports (1280x800 and 1440x900) render cleanly in light and dark mode',
        (WidgetTester tester) async {
      final auth = AuthService();
      final txProvider = TransactionProvider();
      final goalProvider = SavingsGoalProvider();
      final profileProvider = ProfileProvider();
      addTearDown(() {
        txProvider.dispose();
        goalProvider.dispose();
        profileProvider.dispose();
        tester.view.resetPhysicalSize();
      });

      for (final viewport in [const Size(1280, 800), const Size(1440, 900)]) {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1.0;

        for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider<AuthService>.value(value: auth),
                ChangeNotifierProvider<TransactionProvider>.value(
                    value: txProvider),
                ChangeNotifierProvider<SavingsGoalProvider>.value(
                    value: goalProvider),
                ChangeNotifierProvider<ProfileProvider>.value(
                    value: profileProvider),
              ],
              child: MaterialApp(
                theme: theme,
                scrollBehavior: const FinWiseScrollBehavior(),
                home: const MainNavigationShell(initialTab: 0),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider<AuthService>.value(value: auth),
                ChangeNotifierProvider<TransactionProvider>.value(
                    value: txProvider),
                ChangeNotifierProvider<SavingsGoalProvider>.value(
                    value: goalProvider),
                ChangeNotifierProvider<ProfileProvider>.value(
                    value: profileProvider),
              ],
              child: MaterialApp(
                theme: theme,
                scrollBehavior: const FinWiseScrollBehavior(),
                home: const InsightsScreen(),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));
          expect(tester.takeException(), isNull);
        }
      }

      // Verify ResponsivePageContainer constrains max width to AppTheme.maxContentWidth (640)
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ResponsivePageContainer(
              child: SizedBox(key: Key('constrained_probe'), height: 40),
            ),
          ),
        ),
      );
      final probeSize = tester.getSize(find.byKey(const Key('constrained_probe')));
      expect(probeSize.width, lessThanOrEqualTo(AppTheme.maxContentWidth));
    });
  });
}
