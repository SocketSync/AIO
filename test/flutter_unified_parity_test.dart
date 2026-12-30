import 'package:finwise_app/models/finwise_extensions_models.dart';
import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/finwise_extensions_provider.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/ai_chat_screen.dart';
import 'package:finwise_app/screens/report_preview_screen.dart';
import 'package:finwise_app/screens/split_bill_screen.dart';
import 'package:finwise_app/services/realtime_sync_service.dart';
import 'package:finwise_app/services/supabase_service.dart';
import 'package:finwise_app/utils/demo_dataset_helper.dart';
import 'package:finwise_app/widgets/ai_monthly_summary_card.dart';
import 'package:finwise_app/widgets/notifications_center_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SupabaseService.apiBaseUrl resolves fallback and RealtimeSyncService safely no-ops', () {
    expect(SupabaseService.apiBaseUrl, isNotEmpty);
    final sync = RealtimeSyncService();
    sync.startForUser(
      userId: 'u_test',
      onTransactionsChanged: () {},
      onGoalsChanged: () {},
      onExtensionsChanged: () {},
    );
    expect(sync.isSubscribed, isFalse);
    sync.stop();
  });

  test('SplitBillCalculator splits shared items and applies proportional SST + service charge', () {
    final totals = SplitBillCalculator.computeTotals(
      participants: const ['Me', 'Ali', 'Mei'],
      items: [
        SplitBillItem(
          id: 'i1',
          name: 'Pizza',
          price: 60.0,
          sharedBy: {'Me', 'Ali', 'Mei'},
        ),
        SplitBillItem(
          id: 'i2',
          name: 'Iced Tea',
          price: 10.0,
          sharedBy: {'Ali'},
        ),
      ],
      sstPercent: 6.0,
      serviceChargePercent: 10.0,
    );
    // Base: Me=20, Ali=30, Mei=20; Multiplier = 1.16
    expect(totals['Me'], 23.20);
    expect(totals['Ali'], 34.80);
    expect(totals['Mei'], 23.20);
  });

  test('DemoDatasetHelper and NotificationsCenterHelper generate expected sample data and alerts', () {
    final txP = TransactionProvider();
    final goalP = SavingsGoalProvider();
    final extP = FinWiseExtensionsProvider();
    final bundle = DemoDatasetHelper.resetDemoData(
      txProvider: txP,
      goalProvider: goalP,
      extProvider: extP,
      userId: 'demo_user',
    );
    expect(bundle.transactions.length, 12);
    expect(bundle.goals.length, 3);
    expect(bundle.trips.length, 1);
    expect(bundle.holdings.length, 2);
    expect(txP.transactions.length, 12);
    expect(goalP.goals.length, 3);
    expect(extP.trips.first.name, 'Japan27');

    final alerts = NotificationsCenterHelper.computeNotifications(
      transactions: txP.transactions,
      goals: goalP.goals,
      ext: extP,
      monthlyBudget: 2000.0,
    );
    expect(alerts, isNotEmpty);
    expect(alerts.any((a) => a.title.contains('budget')), isTrue);
    expect(alerts.any((a) => a.title.contains('Investing')), isTrue);
    expect(alerts.any((a) => a.title.contains('Upgrade Laptop')), isTrue);
  });

  testWidgets('AiChatScreen, AiMonthlySummaryCard, ReportPreviewScreen, and SplitBillScreen render cleanly', (tester) async {
    final txP = TransactionProvider();
    final goalP = SavingsGoalProvider();
    final extP = FinWiseExtensionsProvider();
    final now = DateTime.now();
    txP.replaceTransactionsForDemo([
      TransactionRecord(
        id: 't1',
        userId: 'u1',
        title: 'Salary',
        amount: 4000,
        type: TransactionType.income,
        categoryId: 'salary',
        date: now,
      ),
      TransactionRecord(
        id: 't2',
        userId: 'u1',
        title: 'Lunch',
        amount: 25,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        date: now,
      ),
    ]);
    goalP.replaceGoalsForDemo([
      SavingsGoal(
        id: 'g1',
        userId: 'u1',
        goalName: 'Trip Fund',
        targetAmount: 3000,
        currentSavedAmount: 1000,
        targetDate: now.add(const Duration(days: 60)),
        createdAt: now,
        updatedAt: now,
      ),
    ]);
    extP.replaceStateForDemo(
      trips: const <TripGroup>[],
      txTripLinks: const {},
      splitOffsets: const {},
      holdings: const <InvestmentHolding>[],
    );

    Widget wrap(Widget child) => MultiProvider(
          providers: [
            ChangeNotifierProvider<TransactionProvider>.value(value: txP),
            ChangeNotifierProvider<SavingsGoalProvider>.value(value: goalP),
            ChangeNotifierProvider<FinWiseExtensionsProvider>.value(value: extP),
          ],
          child: MaterialApp(home: child),
        );

    await tester.pumpWidget(wrap(const AiChatScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Ask FinWise AI'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(wrap(const Scaffold(body: AiMonthlySummaryCard())));
    await tester.pumpAndSettle();
    expect(find.text('AI Monthly Summary'), findsOneWidget);
    expect(find.text('Generate AI Monthly Summary'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(wrap(const ReportPreviewScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Report Preview & Export'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
    expect(find.text('CSV'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(wrap(const SplitBillScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Split Bill'), findsOneWidget);
    expect(find.text('Per-Person Breakdown'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
