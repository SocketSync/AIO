import 'package:finwise_app/models/finwise_extensions_models.dart';
import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/finwise_extensions_provider.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/ai_chat_screen.dart';
import 'package:finwise_app/screens/report_preview_screen.dart';
import 'package:finwise_app/screens/split_bill_screen.dart';
import 'package:finwise_app/services/app_update_service.dart';
import 'package:finwise_app/services/auth_service.dart';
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

  test('InvestmentHolding.fromJson parses real Demo Supabase holdings and provider uses SupabaseService.apiBaseUrl', () {
    final ext = FinWiseExtensionsProvider();
    expect(ext.apiBaseUrlForTesting, SupabaseService.apiBaseUrl);
    expect(ext.apiBaseUrlForTesting.contains('localhost:3456'), isFalse);

    final rows = [
      {
        'id': 'inv_a3da9651',
        'symbol': 'NVDA',
        'name': 'NVIDIA',
        'market': 'US',
        'currency': 'USD',
        'quantity': 0.622,
        'avg_cost': 0.0,
        'last_close_price': 140.11,
      },
      {
        'id': 'inv_91d58228',
        'symbol': '1295.KL',
        'name': 'Public Bank',
        'market': 'MY',
        'currency': 'MYR',
        'quantity': 400.0,
        'avg_cost': 4.49,
        'last_close_price': 4.62,
      },
      {
        'id': 'inv_c78823d2',
        'symbol': '1066.KL',
        'name': 'RHB Bank',
        'market': 'MY',
        'currency': 'MYR',
        'quantity': 200.0,
        'avg_cost': 8.26,
        'last_close_price': 7.60,
      },
      {
        'id': 'inv_a58b7a05',
        'symbol': '1155.KL',
        'name': 'Maybank',
        'market': 'MY',
        'currency': 'MYR',
        'quantity': 200.0,
        'avg_cost': 9.838,
        'last_close_price': 10.26,
      },
      {
        'id': 'inv_ae566e66',
        'symbol': '1155.KL',
        'name': 'Maybank',
        'market': 'MY',
        'currency': 'MYR',
        'quantity': 300.0,
        'avg_cost': 10.23,
        'last_close_price': 10.26,
      },
    ];

    final parsed = rows.map(InvestmentHolding.fromJson).toList();
    expect(parsed.length, 5);
    expect(parsed.first.symbol, 'NVDA');
    expect(parsed.first.avgCost, 0.0);
    expect(parsed.first.lastClosePrice, 140.11);
    expect(parsed.where((h) => h.symbol == '1155.KL').length, 2);
  });

  testWidgets('AiChatScreen builds exact backend context schema and AiMonthlySummaryCard renders structured narrative', (tester) async {
    final now = DateTime.now();
    final ctx = AiChatScreen.buildFinancialContext(
      transactions: [
        TransactionRecord(
          id: 't1',
          userId: 'u1',
          title: 'Salary',
          amount: 5000,
          type: TransactionType.income,
          categoryId: 'salary',
          accountName: 'Maybank',
          accountType: 'Bank',
          date: now,
        ),
        TransactionRecord(
          id: 't2',
          userId: 'u1',
          title: 'Lunch',
          amount: 45,
          type: TransactionType.expense,
          categoryId: 'food_dining',
          accountName: 'MAE',
          accountType: 'E-Wallet',
          date: now,
        ),
      ],
      monthlyBudget: 2000,
      nowOverride: now,
    );

    expect(ctx['availableBalance'], 4955.0);
    expect(ctx['monthlyBudget'], 2000.0);
    expect(ctx['spentThisMonth'], 45.0);
    expect(ctx['remainingBudget'], 1955.0);
    expect(ctx['categoryBreakdown'], isA<List>());
    expect((ctx['categoryBreakdown'] as List).first['category'], 'Food & Dining');
    expect((ctx['categoryBreakdown'] as List).first['amount'], 45.0);
    expect(ctx['accountBalances'], isA<List>());

    final narrative = MonthlySummaryNarrative.fromDynamic({
      'headline': 'Healthy Month',
      'summary': 'Spending stayed well below budget.',
      'highlights': ['Top category: Food & Dining (RM 45.00)'],
      'actionTip': 'Keep saving consistently.',
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AiMonthlySummaryCard(initialNarrative: narrative),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Healthy Month'), findsOneWidget);
    expect(find.text('Spending stayed well below budget.'), findsOneWidget);
    expect(find.text('Top category: Food & Dining (RM 45.00)'), findsOneWidget);
    expect(find.textContaining('Keep saving consistently.'), findsOneWidget);
  });

  test('AppUpdateFeed parses Beta 1.0.3 and detects newer or mandatory updates accurately', () {
    final sameBuild = AppUpdateFeed.fromJson({
      'appVersion': AppUpdateService.currentVersion,
      'buildNumber': AppUpdateService.currentBuildNumber,
      'minSupportedVersion': AppUpdateService.currentVersion,
      'minSupportedBuildNumber': AppUpdateService.currentBuildNumber,
      'channel': 'beta',
      'ipaDownloadPage': 'https://example.com/actions',
      'updates': [
        {
          'id': 'release_beta_1_0_3',
          'version': 'Beta 1.0.3',
          'buildNumber': AppUpdateService.currentBuildNumber,
          'date': '2026-12-31',
          'title': 'FinWise Beta 1.0.3',
          'summary': 'Wallets & Assets breakdown and privacy improvements.',
          'highlights': [
            'General database, session reliability, and security improvements',
          ],
        },
      ],
    });
    expect(sameBuild.latestVersion, 'Beta 1.0.3');
    expect(sameBuild.hasNewerUpdate, isFalse);
    expect(sameBuild.requiresMandatoryUpdate, isFalse);

    final newerBuild = AppUpdateFeed.fromJson({
      'appVersion': 'Beta 1.1.0',
      'buildNumber': AppUpdateService.currentBuildNumber + 1,
      'minSupportedVersion': 'Beta 1.0.3',
      'minSupportedBuildNumber': AppUpdateService.currentBuildNumber,
      'channel': 'beta',
      'ipaDownloadPage': 'https://example.com/actions',
      'updates': [
        {
          'id': 'release_beta_1_1_0',
          'version': 'Beta 1.1.0',
          'buildNumber': AppUpdateService.currentBuildNumber + 1,
          'date': '2027-01-02',
          'title': 'FinWise Beta 1.1.0 Update',
          'summary': 'New improvements.',
          'highlights': ['Faster sync'],
        },
      ],
    });
    expect(newerBuild.hasNewerUpdate, isTrue);
    expect(newerBuild.requiresMandatoryUpdate, isFalse);

    final mandatoryBuild = AppUpdateFeed.fromJson({
      'appVersion': 'Beta 1.2.0',
      'buildNumber': AppUpdateService.currentBuildNumber + 2,
      'minSupportedVersion': 'Beta 1.2.0',
      'minSupportedBuildNumber': AppUpdateService.currentBuildNumber + 2,
      'channel': 'beta',
      'ipaDownloadPage': 'https://example.com/actions',
      'updates': [
        {
          'id': 'release_beta_1_2_0',
          'version': 'Beta 1.2.0',
          'buildNumber': AppUpdateService.currentBuildNumber + 2,
          'date': '2027-01-10',
          'title': 'FinWise Beta 1.2.0',
          'summary': 'Required update.',
          'highlights': ['Updated platform baseline'],
        },
      ],
    });
    expect(mandatoryBuild.requiresMandatoryUpdate, isTrue);

    final sameAlerts = NotificationsCenterHelper.computeNotifications(
      transactions: const [],
      goals: const [],
      updateFeed: sameBuild,
    );
    expect(sameAlerts.any((a) => a.title == 'FinWise Beta 1.0.3'), isTrue);
    expect(sameAlerts.any((a) => a.title.startsWith('New Update Available')), isFalse);

    final newerAlerts = NotificationsCenterHelper.computeNotifications(
      transactions: const [],
      goals: const [],
      updateFeed: newerBuild,
    );
    expect(newerAlerts.first.title, 'New Update Available: Beta 1.1.0');
    expect(newerAlerts.first.badgeLabel, 'NEW');

    final requiredAlerts = NotificationsCenterHelper.computeNotifications(
      transactions: const [],
      goals: const [],
      updateFeed: mandatoryBuild,
    );
    expect(requiredAlerts.first.title, 'Update Required: Beta 1.2.0');
    expect(requiredAlerts.first.badgeLabel, 'REQUIRED');
  });

  testWidgets('Tapping a Beta 1.0.3 release note opens Release Notes dialog', (tester) async {
    final feed = AppUpdateService.defaultFeed;
    final alerts = NotificationsCenterHelper.computeNotifications(
      transactions: const [],
      goals: const [],
      updateFeed: feed,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showNotificationsCenterSheet(
                context,
                items: alerts,
                readIds: const {},
                onMarkedRead: () {},
                updateFeed: feed,
              ),
              child: const Text('Open Bell'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Bell'));
    await tester.pumpAndSettle();

    expect(find.text('Beta 1.0.3'), findsWidgets);
    expect(find.text('FinWise Beta 1.0.3'), findsOneWidget);

    await tester.tap(find.text('FinWise Beta 1.0.3'));
    await tester.pumpAndSettle();

    expect(find.text("What's New"), findsOneWidget);
    expect(
      find.textContaining('General database, session reliability'),
      findsOneWidget,
    );
    expect(find.text('Copy IPA Link'), findsOneWidget);
  });

  test('AuthService scrubs user-scoped financial caches while preserving theme', () async {
    SharedPreferences.setMockInitialValues({
      'theme': 'dark',
      'finwise_ext_v1_user-abc': '{"holdings":[]}',
      'finwise_saved_wallets_v1_user-abc': '[]',
      'profile_monthly_budget_User-ABC': 3200.0,
      'finwise_ai_insight_history_User-ABC': '[]',
      'finwise_read_notifications_v1': ['n1'],
    });
    await AuthService().scrubUserLocalPreferencesForTesting('User-ABC');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme'), 'dark');
    expect(prefs.getString('finwise_ext_v1_user-abc'), isNull);
    expect(prefs.getString('finwise_saved_wallets_v1_user-abc'), isNull);
    expect(prefs.getDouble('profile_monthly_budget_User-ABC'), isNull);
    expect(prefs.getString('finwise_ai_insight_history_User-ABC'), isNull);
    expect(prefs.getStringList('finwise_read_notifications_v1'), isNull);
  });
}
