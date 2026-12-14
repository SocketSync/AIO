import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';

void main() {
  test('AIO-99: category filters update transaction list and summary totals',
      () async {
    final provider = TransactionProvider();
    const userId = 'aio99-filter-test-user';
    await provider.fetchTransactions(userId);

    await provider.addTransaction(
      title: 'Lunch',
      amount: 25,
      type: TransactionType.expense,
      categoryId: 'food',
      date: DateTime(2026, 12, 14),
    );
    await provider.addTransaction(
      title: 'Salary',
      amount: 100,
      type: TransactionType.income,
      categoryId: 'income',
      date: DateTime(2026, 12, 14),
    );

    expect(provider.filteredIncome, 100);
    expect(provider.filteredExpense, 25);
    expect(provider.filteredBalance, 75);

    provider.setCategoryFilter('food');
    expect(
      provider.filteredTransactions.map((transaction) => transaction.title),
      ['Lunch'],
    );
    expect(provider.filteredIncome, 0);
    expect(provider.filteredExpense, 25);
    expect(provider.filteredBalance, -25);
    provider.dispose();
  });
}
