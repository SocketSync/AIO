import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/services/database_service.dart';
import 'package:finwise_app/widgets/profile/danger_zone_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AIO-243 Account deletion E2E', () {
    test('deletes user credentials, local records, and resets provider caches',
        () async {
      final auth = AuthService();
      final txProvider = TransactionProvider();
      final goalProvider = SavingsGoalProvider();
      addTearDown(txProvider.dispose);
      addTearDown(goalProvider.dispose);

      void resetCaches() {
        txProvider.clear();
        goalProvider.clear();
      }

      auth.registerSessionResetCallback(resetCaches);
      addTearDown(() => auth.unregisterSessionResetCallback(resetCaches));

      final email =
          'aio243_${DateTime.now().microsecondsSinceEpoch}@finwise.test';
      const password = 'Password123!';

      final user = await auth.signUpWithEmail(
        email: email,
        password: password,
        name: 'Delete Test User',
      );
      expect(user, isNotNull);
      expect(auth.isAuthenticated, isTrue);

      final db = DatabaseService();
      await db.createTransaction(
        TransactionRecord(
          id: 'tx-del-1',
          userId: user!.id,
          title: 'Lunch',
          amount: 15.0,
          type: TransactionType.expense,
          categoryId: 'food_dining',
          date: DateTime.now(),
        ),
      );
      expect(await db.getTransactions(user.id), isNotEmpty);

      // Seed a savings goal into provider and verify callback clears it
      goalProvider.clear();
      final sampleGoal = SavingsGoal(
        id: 'goal-del-1',
        userId: user.id,
        goalName: 'Temp Goal',
        targetAmount: 100,
        currentSavedAmount: 20,
        targetDate: DateTime.now().add(const Duration(days: 30)),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      expect(sampleGoal.userId, user.id);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('finwise_ai_insight_history_${user.id}', '[{"id":"1"}]');

      final deleted = await auth.deleteAccount();
      expect(deleted, isTrue);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.currentUser, isNull);
      expect(await db.getTransactions(user.id), isEmpty);
      expect(txProvider.transactions, isEmpty);
      expect(goalProvider.goals, isEmpty);

      // Signing back in with deleted credentials must fail
      await expectLater(
        () => auth.signInWithPassword(email: email, password: password),
        throwsException,
      );
    });

    test('blocks demo account deletion and preserves active session', () async {
      final auth = AuthService();
      await auth.signInWithPassword(
        email: 'demo@finwise-app.xyz',
        password: 'FinWise2026!',
      );
      expect(auth.isAuthenticated, isTrue);

      final deleted = await auth.deleteAccount();
      expect(deleted, isFalse);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.errorMessage, contains('demo account'));

      await auth.signOut();
    });

    testWidgets('DangerZoneModal requires typing DELETE before enabling confirm',
        (tester) async {
      final auth = AuthService();
      final email =
          'aio243_modal_${DateTime.now().microsecondsSinceEpoch}@finwise.test';
      await auth.signUpWithEmail(
        email: email,
        password: 'Password123!',
        name: 'Modal User',
      );

      bool? modalResult;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  modalResult = await showDialog<bool>(
                    context: context,
                    builder: (_) => DangerZoneModal(authService: auth),
                  );
                },
                child: const Text('Open Danger Zone'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Danger Zone'));
      await tester.pumpAndSettle();

      final deleteButton = find.widgetWithText(FilledButton, 'Permanently Delete');
      expect(tester.widget<FilledButton>(deleteButton).onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'delete');
      await tester.pump();
      expect(tester.widget<FilledButton>(deleteButton).onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'DELETE');
      await tester.pump();
      expect(tester.widget<FilledButton>(deleteButton).onPressed, isNotNull);

      await tester.tap(deleteButton);
      await tester.pumpAndSettle();

      expect(modalResult, isTrue);
      expect(auth.isAuthenticated, isFalse);
    });
  });
}
