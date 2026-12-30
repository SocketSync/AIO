import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/widgets/spending_trend_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionRecord _tx({
  required String id,
  required double amount,
  required TransactionType type,
  required DateTime date,
}) {
  return TransactionRecord(
    id: id,
    userId: 'u_trend',
    title: 'Tx $id',
    amount: amount,
    type: type,
    categoryId: 'groceries',
    date: date,
  );
}

void main() {
  group('AIO-221: SpendingTrendAggregator', () {
    test('builds 6-month trailing window, excludes income and out-of-window rows', () {
      final records = [
        _tx(id: 'inc', amount: 5000, type: TransactionType.income, date: DateTime(2026, 12, 5)),
        _tx(id: 'old', amount: 900, type: TransactionType.expense, date: DateTime(2026, 5, 1)),
        _tx(id: 'oct', amount: 200, type: TransactionType.expense, date: DateTime(2026, 10, 12)),
        _tx(id: 'nov', amount: 400, type: TransactionType.expense, date: DateTime(2026, 11, 20)),
        _tx(id: 'dec1', amount: 300, type: TransactionType.expense, date: DateTime(2026, 12, 1)),
        _tx(id: 'dec2', amount: 200, type: TransactionType.expense, date: DateTime(2026, 12, 15)),
      ];

      final series = SpendingTrendAggregator.buildMonthlySeries(
        records,
        months: 6,
        referenceDate: DateTime(2026, 12, 27),
      );

      expect(series.length, 6);
      expect(series.map((p) => p.label).toList(), ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']);
      expect(series[3].totalExpense, 200.0);
      expect(series[4].totalExpense, 400.0);
      expect(series[5].totalExpense, 500.0);
      expect(SpendingTrendAggregator.computeDeltaPercent(series), 25.0);
    });

    test('handles zero-spend prior month and short series safely', () {
      final single = [
        const SpendingTrendPoint(year: 2026, month: 12, label: 'Dec', totalExpense: 100),
      ];
      expect(SpendingTrendAggregator.computeDeltaPercent(single), isNull);

      final jump = [
        const SpendingTrendPoint(year: 2026, month: 11, label: 'Nov', totalExpense: 0),
        const SpendingTrendPoint(year: 2026, month: 12, label: 'Dec', totalExpense: 150),
      ];
      expect(SpendingTrendAggregator.computeDeltaPercent(jump), 100.0);
    });
  });

  group('AIO-221: SpendingTrendChart widget', () {
    testWidgets('renders trend bars, month labels, and MoM delta pill', (tester) async {
      final series = [
        const SpendingTrendPoint(year: 2026, month: 10, label: 'Oct', totalExpense: 250),
        const SpendingTrendPoint(year: 2026, month: 11, label: 'Nov', totalExpense: 500),
        const SpendingTrendPoint(year: 2026, month: 12, label: 'Dec', totalExpense: 400),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SpendingTrendChart(series: series),
          ),
        ),
      );

      expect(find.text('Spending Trend'), findsOneWidget);
      expect(find.text('Oct'), findsOneWidget);
      expect(find.text('Nov'), findsOneWidget);
      expect(find.text('Dec'), findsOneWidget);
      expect(find.text('-20.0% MoM'), findsOneWidget);
    });

    testWidgets('renders empty state when all buckets have zero spend', (tester) async {
      final emptySeries = SpendingTrendAggregator.buildMonthlySeries(
        const [],
        months: 3,
        referenceDate: DateTime(2026, 12, 27),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SpendingTrendChart(series: emptySeries),
          ),
        ),
      );

      expect(find.text('No expense trend data yet'), findsOneWidget);
    });
  });
}
