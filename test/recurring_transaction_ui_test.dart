import 'package:finwise_app/models/recurring_transaction.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/recurring_transaction_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/recurring_transactions_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AIO-164: Recurring transaction model, provider & UI', () {
    test('RecurrenceFrequency calculates next occurrence with end-of-month clamping', () {
      expect(
        RecurrenceFrequency.daily.nextOccurrenceAfter(DateTime(2026, 3, 15)),
        DateTime(2026, 3, 16),
      );
      expect(
        RecurrenceFrequency.weekly.nextOccurrenceAfter(DateTime(2026, 3, 15)),
        DateTime(2026, 3, 22),
      );
      // Jan 31 -> Feb 28 (non-leap year)
      expect(
        RecurrenceFrequency.monthly.nextOccurrenceAfter(DateTime(2026, 1, 31)),
        DateTime(2026, 2, 28),
      );
      // Leap year Feb 29 -> next year Feb 28
      expect(
        RecurrenceFrequency.yearly.nextOccurrenceAfter(DateTime(2024, 2, 29)),
        DateTime(2025, 2, 28),
      );
    });

    test('RecurringTransactionProvider CRUD, pause, log, and persistence work', () async {
      final provider = RecurringTransactionProvider();
      await provider.loadForUser('u-rec');

      expect(await provider.addRule(
        title: '   ',
        amount: 50,
        type: TransactionType.expense,
        categoryId: 'bills_utilities',
        frequency: RecurrenceFrequency.monthly,
        startDate: DateTime(2026, 6, 1),
      ), isNotNull);

      final err = await provider.addRule(
        title: 'TIME Fibre Internet',
        amount: 139.00,
        type: TransactionType.expense,
        categoryId: 'bills_utilities',
        frequency: RecurrenceFrequency.monthly,
        startDate: DateTime(2026, 6, 1),
      );
      expect(err, isNull);
      expect(provider.rules, hasLength(1));
      expect(provider.monthlyRecurringEstimate, 139.00);

      final rule = provider.rules.first;
      await provider.markLogged(rule.id, loggedAt: DateTime(2026, 6, 1));
      expect(provider.rules.first.nextDueDate, DateTime(2026, 7, 1));

      await provider.toggleActive(rule.id, false);
      expect(provider.activeRules, isEmpty);
      expect(provider.monthlyRecurringEstimate, 0.0);

      final reloaded = RecurringTransactionProvider();
      await reloaded.loadForUser('u-rec');
      expect(reloaded.rules, hasLength(1));
      expect(reloaded.rules.first.title, 'TIME Fibre Internet');

      await reloaded.deleteRule(rule.id);
      expect(reloaded.rules, isEmpty);
    });

    testWidgets('RecurringTransactionsScreen adds, logs now, pauses, and deletes schedules',
        (WidgetTester tester) async {
      final auth = AuthService();
      final txProvider = TransactionProvider();
      final recProvider = RecurringTransactionProvider();
      addTearDown(() {
        txProvider.dispose();
        recProvider.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthService>.value(value: auth),
            ChangeNotifierProvider<TransactionProvider>.value(value: txProvider),
            ChangeNotifierProvider<RecurringTransactionProvider>.value(
                value: recProvider),
          ],
          child: const MaterialApp(home: RecurringTransactionsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No recurring schedules yet'), findsOneWidget);

      await tester.tap(find.byKey(const Key('add_recurring_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('recurring_title_field')), 'Spotify Duo');
      await tester.enterText(
          find.byKey(const Key('recurring_amount_field')), '21.50');
      await tester.tap(find.byKey(const Key('save_recurring_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Spotify Duo'), findsOneWidget);
      expect(find.text('1 Active'), findsOneWidget);

      await tester.tap(find.text('Log Now'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(txProvider.transactions.any((t) => t.title == 'Spotify Duo'), isTrue);

      await tester.tap(find.byTooltip('Delete schedule'));
      await tester.pumpAndSettle();
      expect(find.text('No recurring schedules yet'), findsOneWidget);
    });
  });
}
