import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';

void main() {
  test('AIO-103: delete removes a transaction from state immediately',
      () async {
    final provider = TransactionProvider();
    const userId = 'aio103-delete-test-user';
    await provider.fetchTransactions(userId);
    await provider.addTransaction(
      title: 'Lunch',
      amount: 25,
      type: TransactionType.expense,
      categoryId: 'food',
      date: DateTime(2026, 12, 14),
    );

    final transactionId = provider.transactions.single.id;
    final deletion = provider.deleteTransaction(transactionId);
    expect(
      provider.transactions
          .any((transaction) => transaction.id == transactionId),
      isFalse,
    );
    expect(await deletion, isTrue);
    expect(provider.errorMessage, isNull);
    provider.dispose();
  });

  test('AIO-103: failed delete exposes a retryable error', () async {
    final provider = TransactionProvider();
    await provider.fetchTransactions('aio103-delete-failure-test-user');

    expect(await provider.deleteTransaction('missing-transaction'), isFalse);
    expect(provider.errorMessage, contains('Please retry'));
    provider.dispose();
  });
}
