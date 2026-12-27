import 'dart:convert';
import 'dart:typed_data';

import '../models/transaction_record.dart';

/// Aggregated monthly financial totals embedded inside a generated PDF report.
class MonthlyReportSummary {
  final int year;
  final int month;
  final int transactionCount;
  final double totalIncome;
  final double totalExpense;
  final double netBalance;
  final double savingsRatePercent;
  final List<MapEntry<String, double>> topCategories;

  const MonthlyReportSummary({
    required this.year,
    required this.month,
    required this.transactionCount,
    required this.totalIncome,
    required this.totalExpense,
    required this.netBalance,
    required this.savingsRatePercent,
    required this.topCategories,
  });
}

/// Dependency-free PDF 1.4 monthly financial statement generator (AIO-236).
///
/// Builds a standards-compliant single-page PDF (`Catalog`, `Pages`, `Page`,
/// Type1 `Helvetica` font, escaped `BT ... ET` content stream, accurate byte
/// offset `xref` table, `trailer`, `startxref`, and `%%EOF`).
class PdfMonthlyReportGenerator {
  static double _round2(double v) => (v * 100).roundToDouble() / 100;

  /// Escapes reserved PDF literal string characters (`\`, `(`, `)`) and strips
  /// non-printable ASCII control characters.
  static String escapePdfText(String input) {
    final printable = input.replaceAll(RegExp(r'[^\x20-\x7E]'), ' ');
    return printable
        .replaceAll(r'\', r'\\')
        .replaceAll('(', r'\(')
        .replaceAll(')', r'\)');
  }

  /// Summarizes all transactions belonging to [year] and [month].
  static MonthlyReportSummary summarizeMonth(
    List<TransactionRecord> transactions, {
    required int year,
    required int month,
  }) {
    final filtered = transactions
        .where((tx) => tx.date.year == year && tx.date.month == month)
        .toList();

    var income = 0.0;
    var expense = 0.0;
    final categoryTotals = <String, double>{};

    for (final tx in filtered) {
      if (!tx.amount.isFinite || tx.amount <= 0) continue;
      if (tx.isIncome) {
        income = _round2(income + tx.amount);
      } else {
        expense = _round2(expense + tx.amount);
        categoryTotals[tx.categoryId] =
            _round2((categoryTotals[tx.categoryId] ?? 0.0) + tx.amount);
      }
    }

    final net = _round2(income - expense);
    final savingsRate =
        income > 0 ? _round2(((income - expense) / income) * 100).clamp(-100.0, 100.0) : 0.0;
    final topCats = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return MonthlyReportSummary(
      year: year,
      month: month,
      transactionCount: filtered.length,
      totalIncome: income,
      totalExpense: expense,
      netBalance: net,
      savingsRatePercent: savingsRate,
      topCategories: topCats.take(6).toList(),
    );
  }

  /// Generates a valid `%PDF-1.4` binary document containing the monthly summary
  /// and top transactions for [year]-[month].
  static Uint8List generateMonthlyPdf({
    required List<TransactionRecord> transactions,
    required int year,
    required int month,
    String currency = 'RM',
  }) {
    final summary = summarizeMonth(transactions, year: year, month: month);
    final monthStr = month.toString().padLeft(2, '0');
    final lines = <String>[
      'FinWise Monthly Financial Report ($year-$monthStr)',
      '------------------------------------------------------------',
      'Transactions recorded: ${summary.transactionCount}',
      'Total Income:          $currency ${summary.totalIncome.toStringAsFixed(2)}',
      'Total Expense:         $currency ${summary.totalExpense.toStringAsFixed(2)}',
      'Net Balance:           $currency ${summary.netBalance.toStringAsFixed(2)}',
      'Savings Rate:          ${summary.savingsRatePercent.toStringAsFixed(1)}%',
      '',
      'Top Expense Categories:',
    ];

    if (summary.topCategories.isEmpty) {
      lines.add('  (No expenses recorded in $year-$monthStr)');
    } else {
      for (final entry in summary.topCategories) {
        lines.add('  - ${entry.key}: $currency ${entry.value.toStringAsFixed(2)}');
      }
    }

    lines.add('');
    lines.add('Recent Transactions:');
    final recent = transactions
        .where((tx) => tx.date.year == year && tx.date.month == month)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    for (final tx in recent.take(15)) {
      final d = '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}-${tx.date.day.toString().padLeft(2, '0')}';
      final sign = tx.isIncome ? '+' : '-';
      lines.add('  $d  $sign$currency ${tx.amount.toStringAsFixed(2)}  ${tx.title}');
    }

    final contentBuilder = StringBuffer();
    contentBuilder.writeln('BT');
    contentBuilder.writeln('/F1 11 Tf');
    contentBuilder.writeln('50 760 Td');
    contentBuilder.writeln('16 TL');
    for (final line in lines) {
      contentBuilder.writeln('(${escapePdfText(line)}) Tj T*');
    }
    contentBuilder.write('ET');
    final streamBytes = latin1.encode(contentBuilder.toString());

    final objects = <String>[
      '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
      '2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n',
      '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>\nendobj\n',
      '4 0 obj\n<< /Length ${streamBytes.length} >>\nstream\n${contentBuilder.toString()}\nendstream\nendobj\n',
      '5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
    ];

    final out = BytesBuilder();
    void writeAscii(String s) => out.add(latin1.encode(s));

    writeAscii('%PDF-1.4\n');
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(out.length);
      writeAscii(obj);
    }

    final xrefOffset = out.length;
    writeAscii('xref\n');
    writeAscii('0 ${objects.length + 1}\n');
    writeAscii('0000000000 65535 f \n');
    for (var i = 1; i <= objects.length; i++) {
      writeAscii('${offsets[i].toString().padLeft(10, '0')} 00000 n \n');
    }

    writeAscii('trailer\n');
    writeAscii('<< /Size ${objects.length + 1} /Root 1 0 R >>\n');
    writeAscii('startxref\n');
    writeAscii('$xrefOffset\n');
    writeAscii('%%EOF\n');

    return out.takeBytes();
  }
}
