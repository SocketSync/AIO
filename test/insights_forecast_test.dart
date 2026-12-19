import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/insights_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/widgets/cash_flow_forecast_chart.dart';

void main() {
  test(
      'AIO-123: CashFlowForecastSeries computes sample baseline and dynamic multi-month series',
      () {
    final now = DateTime.now();
    final monthDates = List<DateTime>.generate(
      6,
      (i) => DateTime(now.year, now.month - 2 + i, 1),
    );

    final emptySeries = CashFlowForecastSeries.fromTransactions(
      const [],
      monthDates: monthDates,
      predictedSurplus: 640,
    );
    expect(emptySeries.isLowData, isTrue);
    expect(emptySeries.points.length, 6);

    final populated = [
      TransactionRecord(
        id: 't1',
        userId: 'u1',
        title: 'Salary',
        amount: 3000,
        type: TransactionType.income,
        categoryId: 'salary',
        date: monthDates[0],
      ),
      TransactionRecord(
        id: 't2',
        userId: 'u1',
        title: 'Rent',
        amount: 1200,
        type: TransactionType.expense,
        categoryId: 'bills_utilities',
        date: monthDates[1],
      ),
      TransactionRecord(
        id: 't3',
        userId: 'u1',
        title: 'Freelance',
        amount: 950,
        type: TransactionType.income,
        categoryId: 'freelance',
        date: monthDates[2],
      ),
    ];

    final liveSeries = CashFlowForecastSeries.fromTransactions(
      populated,
      monthDates: monthDates,
      predictedSurplus: 1400,
    );
    expect(liveSeries.isLowData, isFalse);
    expect(liveSeries.points[0].netAmount, 3000);
    expect(liveSeries.points[1].netAmount, -1200);
    expect(liveSeries.points[2].netAmount, 950);
    expect(liveSeries.points[5].netAmount, closeTo(1400, 0.01));
  });

  testWidgets(
      'AIO-123: InsightsScreen forecast chart renders cleanly in light and dark mode with interactive month tap',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final now = DateTime.now();
    final m0Label =
        DateFormat('MMM yyyy').format(DateTime(now.year, now.month - 2, 1));
    final txProvider = TransactionProvider();

    for (final brightness in [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthService>.value(value: AuthService()),
            ChangeNotifierProvider<TransactionProvider>.value(
                value: txProvider),
          ],
          child: MaterialApp(
            theme: ThemeData(brightness: brightness, useMaterial3: true),
            home: const InsightsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveCashFlowForecastChart), findsOneWidget);
      expect(find.byKey(const Key('forecastSelectedReadout')), findsOneWidget);
      expect(find.textContaining('Sample Projection'), findsOneWidget);

      final firstForecastMonth = find.byKey(const Key('forecast_month_0'));
      await tester.ensureVisible(firstForecastMonth);
      await tester.pumpAndSettle();
      await tester.tap(firstForecastMonth);
      await tester.pumpAndSettle();
      expect(find.text('$m0Label (Actual)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'AIO-178: forecast summary remains readable at narrow width and reports negative large values',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final now = DateTime.now();
    final monthDates = List<DateTime>.generate(
      6,
      (i) => DateTime(now.year, now.month - 2 + i, 1),
    );
    final transactions = [
      TransactionRecord(
        id: 'large-expense',
        userId: 'test-user',
        title: 'Large expense',
        amount: 1250000,
        type: TransactionType.expense,
        categoryId: 'other',
        date: monthDates[2],
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(1.8),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: InteractiveCashFlowForecastChart(
                  transactions: transactions,
                  monthDates: monthDates,
                  predictedSurplus: -1250000,
                  surplusLabel: 'Net cash flow',
                  currency: 'MYR',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final summary = tester.getSemantics(
      find.byKey(const ValueKey('forecast-accessible-summary')),
    );
    expect(
        summary.label, contains('Current month net flow: -MYR 1,250,000.00'));
    expect(summary.label, contains('Warning: net cash flow falls below zero'));
    expect(summary.label, contains('shaded band shows forecast uncertainty'));
    expect(find.byKey(const Key('forecast_month_0')), findsOneWidget);
    expect(tester.takeException(), isNull);

    final forecastValues = find.byKey(const ValueKey('forecast-values'));
    await tester.ensureVisible(forecastValues);
    await tester.pumpAndSettle();
    await tester.tap(forecastValues);
    await tester.pumpAndSettle();
    expect(find.textContaining('MYR 1,250,000.00'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'AIO-178: invalid forecast values expose a useful unavailable state',
      (tester) async {
    final now = DateTime.now();
    final monthDates = List<DateTime>.generate(
      6,
      (i) => DateTime(now.year, now.month - 2 + i, 1),
    );
    final transaction = TransactionRecord(
      id: 'invalid-projection',
      userId: 'test-user',
      title: 'Expense',
      amount: 1,
      type: TransactionType.expense,
      categoryId: 'other',
      date: monthDates[2],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InteractiveCashFlowForecastChart(
            transactions: [transaction],
            monthDates: monthDates,
            predictedSurplus: double.nan,
            surplusLabel: 'Net cash flow',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Forecast data is unavailable. Check your transaction values and try again.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('NaN'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('daily cash-flow chart safely scrubs flat transaction balances',
      (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final transactions = [
      TransactionRecord(
        id: 'income',
        userId: 'u1',
        title: 'Income',
        amount: 100,
        type: TransactionType.income,
        categoryId: 'salary',
        date: today,
      ),
      TransactionRecord(
        id: 'expense',
        userId: 'u1',
        title: 'Expense',
        amount: 100,
        type: TransactionType.expense,
        categoryId: 'other',
        date: today,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: InteractiveCashFlowForecastChart(
                transactions: transactions,
                monthDates: List<DateTime>.generate(
                  6,
                  (index) => DateTime(now.year, now.month - 2 + index, 1),
                ),
                predictedSurplus: 100,
                surplusLabel: '+RM 100',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
        find.byKey(const Key('dailyForecastSelectedReadout')), findsOneWidget);
    final forecastBoundary =
        find.byKey(const Key('dailyForecastRepaintBoundary'));
    expect(forecastBoundary, findsOneWidget);
    await tester.tapAt(tester.getCenter(forecastBoundary));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
