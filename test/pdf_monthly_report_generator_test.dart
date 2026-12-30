import 'dart:convert';

import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/services/pdf_monthly_report_generator.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionRecord _tx({
  required String id,
  required String title,
  required double amount,
  required TransactionType type,
  String categoryId = 'food_dining',
  required DateTime date,
}) {
  return TransactionRecord(
    id: id,
    userId: 'u_pdf',
    title: title,
    amount: amount,
    type: type,
    categoryId: categoryId,
    date: date,
  );
}

void main() {
  test('AIO-236: summarizeMonth computes accurate monthly totals and filters other months', () {
    final records = [
      _tx(id: '1', title: 'Salary', amount: 5000, type: TransactionType.income, categoryId: 'salary', date: DateTime(2026, 12, 1)),
      _tx(id: '2', title: 'Rent', amount: 1200, type: TransactionType.expense, categoryId: 'bills_utilities', date: DateTime(2026, 12, 2)),
      _tx(id: '3', title: 'Grocer (KL)', amount: 300, type: TransactionType.expense, categoryId: 'groceries', date: DateTime(2026, 12, 10)),
      _tx(id: '4', title: 'Old Expense', amount: 999, type: TransactionType.expense, categoryId: 'shopping', date: DateTime(2026, 11, 28)),
    ];

    final summary = PdfMonthlyReportGenerator.summarizeMonth(records, year: 2026, month: 12);
    expect(summary.transactionCount, 3);
    expect(summary.totalIncome, 5000.0);
    expect(summary.totalExpense, 1500.0);
    expect(summary.netBalance, 3500.0);
    expect(summary.savingsRatePercent, 70.0);
    expect(summary.topCategories.first.key, 'bills_utilities');
  });

  test('AIO-236: generateMonthlyPdf emits valid PDF-1.4 structure with escaped text and xref offsets', () {
    final records = [
      _tx(id: '1', title: 'Bonus (Year-End) \\ Net', amount: 2000, type: TransactionType.income, categoryId: 'salary', date: DateTime(2026, 12, 5)),
      _tx(id: '2', title: 'Cafe (KLCC)', amount: 25.5, type: TransactionType.expense, categoryId: 'food_dining', date: DateTime(2026, 12, 12)),
    ];

    final bytes = PdfMonthlyReportGenerator.generateMonthlyPdf(
      transactions: records,
      year: 2026,
      month: 12,
    );
    final text = latin1.decode(bytes);

    expect(text.startsWith('%PDF-1.4\n'), isTrue);
    expect(text, contains('/Type /Catalog'));
    expect(text, contains('/BaseFont /Helvetica'));
    expect(text, contains(r'Cafe \(KLCC\)'));
    expect(text, contains(r'Bonus \(Year-End\) \\ Net'));
    expect(text, contains('xref\n'));
    expect(text, contains('0000000000 65535 f \n'));
    expect(text.trimRight().endsWith('%%EOF'), isTrue);
  });
}
