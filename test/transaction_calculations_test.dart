import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/utils/transaction_calculations.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionRecord _tx({
  required String id,
  required double amount,
  required TransactionType type,
  String categoryId = 'food_dining',
  DateTime? date,
}) {
  return TransactionRecord(
    id: id,
    userId: 'u_calc',
    title: 'Tx $id',
    amount: amount,
    type: type,
    categoryId: categoryId,
    date: date ?? DateTime(2026, 12, 10),
  );
}

void main() {
  group('AIO-196: TransactionCalculations core totals', () {
    test('computes income, expense, net balance, and savings rate accurately', () {
      final records = [
        _tx(id: '1', amount: 4500.00, type: TransactionType.income, categoryId: 'salary'),
        _tx(id: '2', amount: 500.00, type: TransactionType.income, categoryId: 'freelance'),
        _tx(id: '3', amount: 1200.50, type: TransactionType.expense, categoryId: 'bills_utilities'),
        _tx(id: '4', amount: 299.50, type: TransactionType.expense, categoryId: 'groceries'),
      ];

      expect(TransactionCalculations.totalIncome(records), 5000.00);
      expect(TransactionCalculations.totalExpense(records), 1500.00);
      expect(TransactionCalculations.netBalance(records), 3500.00);
      expect(TransactionCalculations.savingsRatePercent(records), 70.00);
    });

    test('matches TransactionProvider income, expense, and balance getters', () async {
      final provider = TransactionProvider();
      await provider.fetchTransactions('calc_provider_user');
      await provider.addTransaction(
        title: 'Allowance',
        amount: 2000.0,
        type: TransactionType.income,
        categoryId: 'salary',
        date: DateTime(2026, 12, 1),
      );
      await provider.addTransaction(
        title: 'Dinner',
        amount: 45.25,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        date: DateTime(2026, 12, 2),
      );

      expect(provider.totalIncome, 2000.0);
      expect(provider.totalExpense, 45.25);
      expect(provider.totalBalance, 1954.75);
    });
  });

  group('AIO-196: category grouping, monthly boundaries, and edge cases', () {
    test('groups expenses by category and ignores income or zero amounts', () {
      final records = [
        _tx(id: '1', amount: 3000.0, type: TransactionType.income, categoryId: 'salary'),
        _tx(id: '2', amount: 0.10, type: TransactionType.expense, categoryId: 'food_dining'),
        _tx(id: '3', amount: 0.20, type: TransactionType.expense, categoryId: 'food_dining'),
        _tx(id: '4', amount: 75.50, type: TransactionType.expense, categoryId: 'groceries'),
        _tx(id: '5', amount: 0.0, type: TransactionType.expense, categoryId: 'shopping'),
        _tx(id: '6', amount: -25.0, type: TransactionType.expense, categoryId: 'shopping'),
      ];

      final grouped = TransactionCalculations.groupExpensesByCategory(records);
      expect(grouped, {'food_dining': 0.30, 'groceries': 75.50});
      expect(grouped.containsKey('salary'), isFalse);
      expect(grouped.containsKey('shopping'), isFalse);
    });

    test('handles empty lists, NaN/infinite amounts, and single-type ledgers safely', () {
      expect(TransactionCalculations.totalIncome(const []), 0.0);
      expect(TransactionCalculations.totalExpense(const []), 0.0);
      expect(TransactionCalculations.netBalance(const []), 0.0);
      expect(TransactionCalculations.savingsRatePercent(const []), 0.0);
      expect(TransactionCalculations.groupExpensesByCategory(const []), isEmpty);

      final weirdRecords = [
        _tx(id: '1', amount: double.nan, type: TransactionType.expense),
        _tx(id: '2', amount: double.infinity, type: TransactionType.income),
        _tx(id: '3', amount: 120.0, type: TransactionType.expense, categoryId: 'transport'),
      ];
      expect(TransactionCalculations.totalIncome(weirdRecords), 0.0);
      expect(TransactionCalculations.totalExpense(weirdRecords), 120.0);
      expect(TransactionCalculations.netBalance(weirdRecords), -120.0);
      expect(TransactionCalculations.savingsRatePercent(weirdRecords), 0.0);
    });

    test('filters transactions cleanly across month and year boundaries', () {
      final records = [
        _tx(id: '1', amount: 100, type: TransactionType.expense, date: DateTime(2025, 12, 31, 23, 59)),
        _tx(id: '2', amount: 250, type: TransactionType.expense, date: DateTime(2026, 1, 1, 0, 0)),
        _tx(id: '3', amount: 90, type: TransactionType.expense, date: DateTime(2026, 1, 31)),
      ];

      final dec = TransactionCalculations.filterByMonth(records, 2025, 12);
      final jan = TransactionCalculations.filterByMonth(records, 2026, 1);

      expect(dec.map((t) => t.id), ['1']);
      expect(TransactionCalculations.totalExpense(dec), 100.0);
      expect(jan.map((t) => t.id), ['2', '3']);
      expect(TransactionCalculations.totalExpense(jan), 340.0);
    });
  });
}
