import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-205: Transaction CRUD integration flow', () {
    test('create, read/filter, update, and delete transaction end-to-end', () async {
      final provider = TransactionProvider();
      addTearDown(provider.dispose);

      // 1. CREATE
      final createdOk = await provider.addTransaction(
        title: 'Village Grocer Weekly Run',
        amount: 145.50,
        type: TransactionType.expense,
        categoryId: 'Groceries',
        accountType: 'Bank',
        accountName: 'Maybank',
        date: DateTime(2026, 12, 10),
        notes: 'Fresh produce and pantry restock',
      );
      expect(createdOk, isTrue);
      expect(provider.transactions, hasLength(1));

      final created = provider.transactions.first;
      expect(created.title, 'Village Grocer Weekly Run');
      expect(created.amount, 145.50);
      expect(created.accountName, 'Maybank');

      // 2. READ / FILTER
      expect(provider.filteredTransactions.map((t) => t.id), contains(created.id));

      // 3. UPDATE
      final updatedRecord = TransactionRecord(
        id: created.id,
        userId: created.userId,
        title: 'Village Grocer Updated',
        amount: 162.75,
        type: created.type,
        categoryId: created.categoryId,
        accountType: 'E-Wallet',
        accountName: 'TNG eWallet',
        date: created.date,
        notes: 'Added bakery items',
        receiptItems: created.receiptItems,
      );

      final updatedOk = await provider.updateTransaction(updatedRecord);
      expect(updatedOk, isTrue);
      expect(provider.transactions.first.title, 'Village Grocer Updated');
      expect(provider.transactions.first.amount, 162.75);
      expect(provider.transactions.first.accountName, 'TNG eWallet');

      // 4. DELETE
      final deletedOk = await provider.deleteTransaction(created.id);
      expect(deletedOk, isTrue);
      expect(provider.transactions, isEmpty);
    });
  });
}
