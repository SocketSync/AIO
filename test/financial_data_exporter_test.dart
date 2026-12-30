import 'dart:convert';

import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/services/financial_data_exporter.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionRecord _tx({
  required String id,
  required String title,
  required double amount,
  required TransactionType type,
  String categoryId = 'food_dining',
  DateTime? date,
  String? notes,
}) {
  return TransactionRecord(
    id: id,
    userId: 'u_exp',
    title: title,
    amount: amount,
    type: type,
    categoryId: categoryId,
    date: date ?? DateTime(2026, 12, 15),
    notes: notes,
  );
}

void main() {
  final sampleTxs = [
    _tx(
      id: 't1',
      title: 'Salary',
      amount: 4000.0,
      type: TransactionType.income,
      categoryId: 'salary',
      date: DateTime(2026, 12, 1),
    ),
    _tx(
      id: 't2',
      title: '=CMD|calc, "Promo"',
      amount: 55.5,
      type: TransactionType.expense,
      categoryId: 'food_dining',
      date: DateTime(2026, 12, 10),
      notes: '@formula',
    ),
    _tx(
      id: 't3',
      title: 'Groceries',
      amount: 144.5,
      type: TransactionType.expense,
      categoryId: 'groceries',
      date: DateTime(2026, 11, 20),
    ),
  ];

  final sampleGoal = SavingsGoal(
    id: 'g1',
    userId: 'u_exp',
    goalName: 'Emergency Fund',
    targetAmount: 5000,
    currentSavedAmount: 2500,
    targetDate: DateTime(2027, 12, 1),
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
  );

  test('AIO-235: CSV exporter neutralizes formula injection and escapes quotes/commas', () {
    final csv = FinancialDataExporter.exportTransactionsCsv(
      sampleTxs,
      filter: FinancialExportFilter(
        startDate: DateTime(2026, 12, 1),
        type: TransactionType.expense,
      ),
    );

    expect(csv, contains('id,date,type,category,title,account,amount,currency,notes'));
    expect(csv, contains('"\'=CMD|calc, ""Promo"""'));
    expect(csv, contains("'@formula"));
    expect(csv, isNot(contains('Salary')));
    expect(csv, isNot(contains('Groceries')));
  });

  test('AIO-235: JSON exporter emits summary metrics, transactions, and goals', () {
    final raw = FinancialDataExporter.exportFullJson(
      transactions: sampleTxs,
      savingsGoals: [sampleGoal],
      exportedAt: DateTime(2026, 12, 27, 10, 0),
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final summary = decoded['summary'] as Map<String, dynamic>;

    expect(decoded['schemaVersion'], '1.0.0');
    expect(summary['transactionCount'], 3);
    expect(summary['totalIncome'], 4000.0);
    expect(summary['totalExpense'], 200.0);
    expect(summary['netBalance'], 3800.0);
    expect(summary['savingsGoalCount'], 1);
  });

  test('AIO-235: Markdown exporter includes totals table and savings goal progress', () {
    final md = FinancialDataExporter.exportMarkdownDigest(
      transactions: sampleTxs,
      savingsGoals: [sampleGoal],
    );

    expect(md, contains('# FinWise Financial Export Digest'));
    expect(md, contains('**Total Income:** RM 4000.00'));
    expect(md, contains('**Total Expense:** RM 200.00'));
    expect(md, contains('**Net Balance:** RM 3800.00'));
    expect(md, contains('Emergency Fund'));
  });
}
