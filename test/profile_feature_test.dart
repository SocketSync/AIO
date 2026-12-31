import 'package:finwise_app/providers/profile_provider.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/budgets_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/widgets/profile/danger_zone_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Profile provider validates required fields and username', () {
    final provider = ProfileProvider();

    provider.setDisplayName('');
    provider.setUsername('valid_user');
    provider.setBio('A short bio');
    expect(provider.validate(), 'Display name is required.');

    provider.setDisplayName('Jane Doe');
    provider.setUsername('bad name');
    expect(provider.validate(),
        'Username must be 3-30 characters using letters, numbers, or underscores.');

    provider.setUsername('jane_doe');
    provider.setBio(List.filled(161, 'x').join());
    expect(provider.validate(), 'Bio must be 160 characters or fewer.');

    provider.setBio('A short bio');
    expect(provider.validate(), isNull);
  });

  test('Profile provider stays clean before loading', () {
    final provider = ProfileProvider();
    expect(provider.isDirty, isFalse);
    provider.setDisplayName('Jane Doe');
    expect(provider.isDirty, isFalse);
  });

  testWidgets('Danger zone requires typing DELETE', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => DangerZoneModal(
                      authService: AuthService(),
                    ),
                  );
                },
                child: const Text('Open Danger Zone'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Danger Zone'));
    await tester.pump();

    final deleteButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Permanently Delete'),
    );
    expect(deleteButton.onPressed, isNull);

    await tester.enterText(
      find.widgetWithText(TextField, 'Type DELETE to confirm'),
      'DELETE',
    );
    await tester.pump();

    final enabledButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Permanently Delete'),
    );
    expect(enabledButton.onPressed, isNotNull);
  });

  test('Profile provider updates and clears monthly budget cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = ProfileProvider();
    final auth = AuthService();

    final rejectedZero = await provider.updateMonthlyBudget(auth, 0);
    expect(rejectedZero, isFalse);
    expect(provider.errorMessage, 'Monthly budget must be greater than 0.');
    expect(provider.monthlyBudget, 2500);

    final rejectedNegative = await provider.updateMonthlyBudget(auth, -50);
    expect(rejectedNegative, isFalse);

    final accepted = await provider.updateMonthlyBudget(auth, 4200.556);
    expect(accepted, isTrue);
    expect(provider.monthlyBudget, 4200.56);
    expect(provider.errorMessage, isNull);

    provider.clear();
    expect(provider.monthlyBudget, 2500);
    expect(provider.hasLoaded, isFalse);
  });

  testWidgets('BudgetsScreen displays and edits live ProfileProvider budget',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthService();
    final txProvider = TransactionProvider();
    final goalProvider = SavingsGoalProvider();
    final profileProvider = ProfileProvider();

    expect(await profileProvider.updateMonthlyBudget(auth, 4200.0), isTrue);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: auth),
          ChangeNotifierProvider<TransactionProvider>.value(value: txProvider),
          ChangeNotifierProvider<SavingsGoalProvider>.value(
            value: goalProvider,
          ),
          ChangeNotifierProvider<ProfileProvider>.value(value: profileProvider),
        ],
        child: const MaterialApp(
          home: BudgetsScreen(initialTab: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('4,200.00'), findsWidgets);
    expect(find.textContaining('2,500.00'), findsNothing);

    await tester.tap(find.byKey(const Key('edit_monthly_budget_button')));
    await tester.pumpAndSettle();

    expect(find.text('Edit Monthly Budget'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '3800');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(profileProvider.monthlyBudget, 3800.0);
    expect(find.textContaining('3,800.00'), findsWidgets);
  });
}
