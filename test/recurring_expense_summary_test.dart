import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/models/recurring_expense_summary.dart';
import 'package:finwise_app/models/transaction_record.dart';

void main() {
  TransactionRecord makeTx({
    required String id,
    required String title,
    required double amount,
    required DateTime date,
    TransactionType type = TransactionType.expense,
    String categoryId = 'bills_utilities',
    String? accountType,
  }) {
    return TransactionRecord(
      id: id,
      userId: 'user-1',
      title: title,
      amount: amount,
      type: type,
      categoryId: categoryId,
      accountType: accountType,
      date: date,
    );
  }

  group('AIO-228: RecurringExpenseAnalyzer', () {
    test('detects multi-month recurring merchants and utility bills', () {
      final txs = [
        makeTx(id: '1', title: 'Unifi Fibre', amount: 129.0, date: DateTime(2026, 10, 5)),
        makeTx(id: '2', title: 'Unifi Fibre', amount: 129.0, date: DateTime(2026, 11, 5)),
        makeTx(id: '3', title: 'Unifi Fibre', amount: 129.0, date: DateTime(2026, 12, 5)),
        makeTx(id: '4', title: 'Spotify Family', amount: 24.9, date: DateTime(2026, 12, 8), categoryId: 'entertainment'),
        makeTx(id: '5', title: 'One-off Coffee', amount: 14.0, date: DateTime(2026, 12, 10), categoryId: 'food_dining'),
        makeTx(id: '6', title: 'Salary', amount: 5000.0, date: DateTime(2026, 12, 1), type: TransactionType.income, categoryId: 'salary'),
      ];

      final summary = RecurringExpenseAnalyzer.analyze(txs, referenceMonth: DateTime(2026, 12, 1));
      expect(summary.hasRecurring, isTrue);
      expect(summary.items.length, 2);
      expect(summary.items.first.displayTitle, 'Unifi Fibre');
      expect(summary.items.first.monthCount, 3);
      expect(summary.totalMonthlyRecurring, 153.9);
      expect(summary.totalAnnualizedRecurring, 1846.8);
    });

    test('excludes investing holdings and handles empty list safely', () {
      final empty = RecurringExpenseAnalyzer.analyze(const []);
      expect(empty.hasRecurring, isFalse);
      expect(empty.totalMonthlyRecurring, 0);

      final invOnly = RecurringExpenseAnalyzer.analyze([
        makeTx(id: 'inv1', title: 'Moomoo Deposit', amount: 500, date: DateTime(2026, 11, 1), categoryId: 'investments', accountType: 'investment'),
        makeTx(id: 'inv2', title: 'Moomoo Deposit', amount: 500, date: DateTime(2026, 12, 1), categoryId: 'investments', accountType: 'investment'),
      ]);
      expect(invOnly.hasRecurring, isFalse);
    });
  });
}
