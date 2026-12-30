import 'package:finwise_app/models/category_spending_trend.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/widgets/category_spending_trend_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionRecord _tx({
  required String id,
  required String categoryId,
  required double amount,
  required DateTime date,
  TransactionType type = TransactionType.expense,
}) {
  return TransactionRecord(
    id: id,
    userId: 'user-1',
    title: 'Sample $id',
    amount: amount,
    type: type,
    categoryId: categoryId,
    date: date,
  );
}

void main() {
  final refDate = DateTime(2026, 12, 15);

  group('CategorySpendingTrendCalculator', () {
    test('returns empty summary when transactions are empty', () {
      final summary = CategorySpendingTrendCalculator.compute(
        const [],
        now: refDate,
      );
      expect(summary.hasTrends, isFalse);
      expect(summary.items, isEmpty);
      expect(summary.insufficientDataCategoryCount, 0);
      expect(summary.months.length, 3);
    });

    test('filters out single-month categories and ignores income', () {
      final txs = [
        _tx(
          id: '1',
          categoryId: 'food_dining',
          amount: 100,
          date: DateTime(2026, 11, 10),
        ),
        _tx(
          id: '2',
          categoryId: 'food_dining',
          amount: 150,
          date: DateTime(2026, 12, 10),
        ),
        // Only 1 month of shopping -> insufficient data
        _tx(
          id: '3',
          categoryId: 'shopping',
          amount: 200,
          date: DateTime(2026, 12, 5),
        ),
        // Income must be ignored
        _tx(
          id: '4',
          categoryId: 'salary',
          amount: 3000,
          date: DateTime(2026, 11, 1),
          type: TransactionType.income,
        ),
        _tx(
          id: '5',
          categoryId: 'salary',
          amount: 3200,
          date: DateTime(2026, 12, 1),
          type: TransactionType.income,
        ),
      ];

      final summary = CategorySpendingTrendCalculator.compute(
        txs,
        now: refDate,
      );

      expect(summary.items.length, 1);
      expect(summary.items.first.categoryId, 'food_dining');
      expect(summary.items.first.direction, TrendDirection.up);
      expect(summary.items.first.percentChange, closeTo(50.0, 0.01));
      expect(summary.insufficientDataCategoryCount, 1);
    });

    test('classifies up, down, and stable directions correctly', () {
      final txs = [
        // Food up +25%
        _tx(id: 'f1', categoryId: 'food_dining', amount: 200, date: DateTime(2026, 11, 2)),
        _tx(id: 'f2', categoryId: 'food_dining', amount: 250, date: DateTime(2026, 12, 2)),
        // Transport down -20%
        _tx(id: 't1', categoryId: 'transportation', amount: 100, date: DateTime(2026, 11, 3)),
        _tx(id: 't2', categoryId: 'transportation', amount: 80, date: DateTime(2026, 12, 3)),
        // Groceries stable (+1%)
        _tx(id: 'g1', categoryId: 'groceries', amount: 100, date: DateTime(2026, 11, 4)),
        _tx(id: 'g2', categoryId: 'groceries', amount: 101, date: DateTime(2026, 12, 4)),
      ];

      final summary = CategorySpendingTrendCalculator.compute(txs, now: refDate);
      final byId = {for (final item in summary.items) item.categoryId: item};

      expect(byId['food_dining']?.direction, TrendDirection.up);
      expect(byId['transportation']?.direction, TrendDirection.down);
      expect(byId['groceries']?.direction, TrendDirection.stable);
      // Sorted by |delta| descending: food (50), transport (20), groceries (1)
      expect(summary.items.map((e) => e.categoryId).toList(), [
        'food_dining',
        'transportation',
        'groceries',
      ]);
    });
  });

  group('CategorySpendingTrendCard widget', () {
    testWidgets('renders insufficient data state when data is sparse', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CategorySpendingTrendCard(
                referenceDate: refDate,
                transactions: [
                  _tx(
                    id: 'only-one',
                    categoryId: 'shopping',
                    amount: 99,
                    date: DateTime(2026, 12, 5),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Category Spending Trends'), findsOneWidget);
      expect(find.text('Not enough multi-month data yet'), findsOneWidget);
    });

    testWidgets('renders qualifying categories with badges', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CategorySpendingTrendCard(
                referenceDate: refDate,
                transactions: [
                  _tx(
                    id: '1',
                    categoryId: 'food_dining',
                    amount: 100,
                    date: DateTime(2026, 11, 5),
                  ),
                  _tx(
                    id: '2',
                    categoryId: 'food_dining',
                    amount: 140,
                    date: DateTime(2026, 12, 5),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Food & Dining'), findsOneWidget);
      expect(find.text('+40.0%'), findsOneWidget);
      expect(find.text('1 tracked'), findsOneWidget);
    });
  });
}
