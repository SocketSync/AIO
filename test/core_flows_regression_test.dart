import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/services/auth_service.dart';

void main() {
  group('AIO-251 Core Regression Checks (Auth, Transactions, Balances)', () {
    test('AuthService hashes passwords deterministically with SHA-256', () {
      final hash1 = AuthService.hashPassword('FinWise2026!');
      final hash2 = AuthService.hashPassword('FinWise2026!');
      final diffHash = AuthService.hashPassword('DifferentPass!');

      expect(hash1, equals(hash2));
      expect(hash1.length, equals(64));
      expect(hash1, isNot(equals(diffHash)));
    });

    test('TransactionProvider tracks income, expense, net balance, and updates', () async {
      final provider = TransactionProvider();
      addTearDown(provider.dispose);

      await provider.addTransaction(
        title: 'Monthly Salary',
        amount: 5500.00,
        type: TransactionType.income,
        categoryId: 'salary',
        accountType: 'Bank',
        accountName: 'Maybank',
        date: DateTime(2026, 12, 1),
      );

      await provider.addTransaction(
        title: 'Lunch Nasi Lemak',
        amount: 15.50,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        accountType: 'Cash',
        accountName: 'Cash',
        date: DateTime(2026, 12, 5),
      );

      await provider.addTransaction(
        title: 'Grab Ride',
        amount: 24.50,
        type: TransactionType.expense,
        categoryId: 'transportation',
        accountType: 'E-Wallet',
        accountName: 'TNG eWallet',
        date: DateTime(2026, 12, 6),
      );

      expect(provider.transactions.length, equals(3));
      expect(provider.totalIncome, closeTo(5500.00, 0.001));
      expect(provider.totalExpense, closeTo(40.00, 0.001));
      expect(provider.totalBalance, closeTo(5460.00, 0.001));
      expect(provider.allTimeBalance, closeTo(5460.00, 0.001));

      // Verify single-record update preserves sibling records
      final lunch = provider.transactions.firstWhere((t) => t.title == 'Lunch Nasi Lemak');
      final edited = lunch.copyWith(amount: 20.00, accountName: 'Public Bank');
      await provider.updateTransaction(edited);

      expect(provider.totalExpense, closeTo(44.50, 0.001));
      expect(provider.totalBalance, closeTo(5455.50, 0.001));
      final grab = provider.transactions.firstWhere((t) => t.title == 'Grab Ride');
      expect(grab.accountName, equals('TNG eWallet'));
    });

    test('TransactionProvider month scoping isolates monthly balance accurately', () async {
      final provider = TransactionProvider();
      addTearDown(provider.dispose);

      await provider.addTransaction(
        title: 'Nov Income',
        amount: 3000.00,
        type: TransactionType.income,
        categoryId: 'salary',
        date: DateTime(2026, 11, 1),
      );
      await provider.addTransaction(
        title: 'Dec Income',
        amount: 4000.00,
        type: TransactionType.income,
        categoryId: 'salary',
        date: DateTime(2026, 12, 1),
      );
      await provider.addTransaction(
        title: 'Dec Expense',
        amount: 500.00,
        type: TransactionType.expense,
        categoryId: 'groceries',
        date: DateTime(2026, 12, 10),
      );

      provider.setMonthFilter(DateTime(2026, 12, 1));
      expect(provider.totalIncome, closeTo(4000.00, 0.001));
      expect(provider.totalExpense, closeTo(500.00, 0.001));
      expect(provider.totalBalance, closeTo(3500.00, 0.001));
      expect(provider.allTimeBalance, closeTo(6500.00, 0.001));
    });
  });
}
