import 'package:finwise_app/providers/theme_provider.dart';
import 'package:finwise_app/theme/app_theme.dart';
import 'package:finwise_app/widgets/finwise_top_bar_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('AIO-315: FinWiseTopBarActions renders Notification, Theme Toggle, and Profile consistently',
      (WidgetTester tester) async {
    final themeProvider = ThemeProvider();
    var profileTapped = false;

    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>.value(
        value: themeProvider,
        child: Consumer<ThemeProvider>(
          builder: (context, theme, _) => MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: theme.themeMode,
            home: Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                title: const Text('Goals & Insights'),
                actions: [
                  FinWiseTopBarActions(
                    onProfileTap: () => profileTapped = true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('topbar_notifications_btn')), findsOneWidget);
    expect(find.byKey(const Key('topbar_theme_toggle_btn')), findsOneWidget);
    expect(find.byKey(const Key('topbar_profile_btn')), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);

    await tester.tap(find.byKey(const Key('topbar_theme_toggle_btn')));
    await tester.pumpAndSettle();
    expect(themeProvider.themeMode, ThemeMode.dark);

    await tester.tap(find.byKey(const Key('topbar_profile_btn')));
    await tester.pumpAndSettle();
    expect(profileTapped, isTrue);
  });
}