import 'package:finwise_app/providers/theme_provider.dart';
import 'package:finwise_app/theme/app_theme.dart';
import 'package:finwise_app/widgets/finwise_top_bar_actions.dart';
import 'package:finwise_app/widgets/theme_reveal_host.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('ThemeRevealHost smoothly toggles Light <-> Dark via top-bar button without errors',
      (WidgetTester tester) async {
    final themeProvider = ThemeProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>.value(
        value: themeProvider,
        child: Consumer<ThemeProvider>(
          builder: (context, theme, _) => MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: theme.themeMode,
            themeAnimationDuration: theme.skipMaterialLerp
                ? Duration.zero
                : const Duration(milliseconds: 240),
            themeAnimationCurve: Curves.easeInOutCubic,
            builder: (context, child) => ThemeRevealHost(
              child: child ?? const SizedBox.shrink(),
            ),
            home: Scaffold(
              appBar: AppBar(
                title: const Text('FinWise'),
                actions: const [FinWiseTopBarActions()],
              ),
              body: const Center(child: Text('Body')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(themeProvider.themeMode, ThemeMode.light);

    // Toggle to Dark Mode
    await tester.tap(find.byKey(const Key('topbar_theme_toggle_btn')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(themeProvider.themeMode, ThemeMode.dark);
    expect(themeProvider.skipMaterialLerp, isFalse);

    // Rapid toggle back to Light Mode
    await tester.tap(find.byKey(const Key('topbar_theme_toggle_btn')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpAndSettle();
    expect(themeProvider.themeMode, ThemeMode.light);
    expect(themeProvider.skipMaterialLerp, isFalse);
  });

  testWidgets('ThemeRevealHost respects MediaQuery disableAnimations accessibility flag',
      (WidgetTester tester) async {
    final themeProvider = ThemeProvider();

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: ChangeNotifierProvider<ThemeProvider>.value(
          value: themeProvider,
          child: Consumer<ThemeProvider>(
            builder: (context, theme, _) => MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: theme.themeMode,
              builder: (context, child) => ThemeRevealHost(
                child: child ?? const SizedBox.shrink(),
              ),
              home: Scaffold(
                appBar: AppBar(actions: const [FinWiseTopBarActions()]),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('topbar_theme_toggle_btn')));
    await tester.pumpAndSettle();
    expect(themeProvider.themeMode, ThemeMode.dark);
  });
}
