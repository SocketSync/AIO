import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finwise_app/providers/currency_provider.dart';
import 'package:finwise_app/providers/profile_provider.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/theme_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/profile_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/services/database_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AuthService().signOut();
  });

  tearDown(() async {
    await AuthService().signOut();
  });

  test('AIO-138: service and provider layers block demo profile mutations', () async {
    final auth = AuthService();
    await auth.signInWithPassword(
      email: AuthService.demoEmail,
      password: r'FinWise2026!',
    );
    expect(auth.isDemoUser, isTrue);

    final updatedProfile = await auth.updateUserProfile(
      newName: 'Hacked Demo',
      newEmail: AuthService.demoEmail,
    );
    expect(updatedProfile, isFalse);
    expect(auth.errorMessage, contains('demo account'));

    final updatedPw = await auth.updatePassword('NewPass123!');
    expect(updatedPw, isFalse);

    final deleted = await auth.deleteAccount();
    expect(deleted, isFalse);

    final profileProvider = ProfileProvider();
    expect(profileProvider.isDemoAccount(auth), isTrue);
    final saved = await profileProvider.save(auth);
    expect(saved, isFalse);

    expect(
      () => DatabaseService().updateFullUserProfile(
        userId: AuthService.demoUserId,
        displayName: 'Mutated',
        email: AuthService.demoEmail,
      ),
      throwsStateError,
    );
  });

  testWidgets('AIO-138: ProfileScreen shows read-only banner and disables mutating actions for demo account',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final auth = AuthService();
    await auth.signInWithPassword(
      email: AuthService.demoEmail,
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(create: (_) => TransactionProvider()),
          ChangeNotifierProvider(create: (_) => SavingsGoalProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => CurrencyProvider()),
        ],
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('demoReadOnlyBanner')), findsOneWidget);
    expect(find.text('Demo Profile is Read-Only'), findsOneWidget);

    final deleteBtn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Delete Account'),
    );
    expect(deleteBtn.onPressed, isNull);
  });
}
