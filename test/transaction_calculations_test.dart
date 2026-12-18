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
}
