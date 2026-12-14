import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/models/monthly_category_breakdown.dart';
import 'package:finwise_app/models/transaction_record.dart';

TransactionRecord _transaction({
  required String id,
  required String categoryId,
  required double amount,
  required TransactionType type,
  required DateTime date,
}) {
  return TransactionRecord(
    id: id,
    userId: 'user',
    title: id,
    amount: amount,
    type: type,
    categoryId: categoryId,
    date: date,
  );
}

void main() {
  group('MonthlyCategoryBreakdown.fromTransactions', () {
    test('groups current-month expenses and calculates sorted shares', () {
      final result = MonthlyCategoryBreakdown.fromTransactions(
        [
          _transaction(
            id: 'food-1',
            categoryId: 'food_dining',
            amount: 25,
            type: TransactionType.expense,
            date: DateTime(2026, 12, 1),
          ),
          _transaction(
            id: 'food-2',
            categoryId: 'food_dining',
            amount: 15,
            type: TransactionType.expense,
            date: DateTime(2026, 12, 8),
          ),
          _transaction(
            id: 'transport',
            categoryId: 'transportation',
            amount: 40,
            type: TransactionType.expense,
            date: DateTime(2026, 12, 9),
          ),
          _transaction(
            id: 'income',
            categoryId: 'salary',
            amount: 1000,
            type: TransactionType.income,
            date: DateTime(2026, 12, 10),
          ),
          _transaction(
            id: 'last-month',
            categoryId: 'shopping',
            amount: 500,
            type: TransactionType.expense,
            date: DateTime(2026, 11, 30),
          ),
        ],
        DateTime(2026, 12),
      );

      expect(result.map((item) => item.categoryId), [
        'food_dining',
        'transportation',
      ]);
      expect(result.map((item) => item.amount), [40, 40]);
      expect(result.map((item) => item.percentage), [0.5, 0.5]);
    });

    test('returns an empty breakdown when there are no monthly expenses', () {
      final result = MonthlyCategoryBreakdown.fromTransactions(
        [
          _transaction(
            id: 'income',
            categoryId: 'salary',
            amount: 1000,
            type: TransactionType.income,
            date: DateTime(2026, 12, 10),
          ),
        ],
        DateTime(2026, 12),
      );

      expect(result, isEmpty);
    });
  });
}
