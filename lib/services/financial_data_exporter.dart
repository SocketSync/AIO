import 'dart:convert';

import '../models/savings_goal.dart';
import '../models/transaction_record.dart';

/// Supported export formats for FinWise financial data exports (AIO-235).
enum FinancialExportFormat {
  csv,
  json,
  markdown,
}

/// Optional filtering criteria applied prior to exporting transaction data.
class FinancialExportFilter {
  final DateTime? startDate;
  final DateTime? endDate;
  final TransactionType? type;
  final String? categoryId;

  const FinancialExportFilter({
    this.startDate,
    this.endDate,
    this.type,
    this.categoryId,
  });

  bool matches(TransactionRecord tx) {
    if (startDate != null && tx.date.isBefore(startDate!)) return false;
    if (endDate != null && tx.date.isAfter(endDate!)) return false;
    if (type != null && tx.type != type) return false;
    if (categoryId != null && categoryId!.isNotEmpty && tx.categoryId != categoryId) {
      return false;
    }
    return true;
  }
}

/// Multi-format financial data exporter supporting RFC-4180 CSV (with formula
/// injection neutralization), structured JSON, and human-readable Markdown (AIO-235).
class FinancialDataExporter {
  static double _round2(double v) => (v * 100).roundToDouble() / 100;

  static String _formatDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  /// Neutralizes spreadsheet formula injection (`=`, `+`, `-`, `@`) and applies
  /// RFC-4180 double-quote escaping.
  static String escapeCsvCell(Object? raw) {
    var value = raw == null ? '' : raw.toString();
    if (value.isNotEmpty &&
        (value.startsWith('=') ||
            value.startsWith('+') ||
            value.startsWith('-') ||
            value.startsWith('@'))) {
      value = "'$value";
    }
    final needsQuoting = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (needsQuoting) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  /// Applies [filter] to [transactions], preserving chronological ordering.
  static List<TransactionRecord> filterTransactions(
    List<TransactionRecord> transactions, {
    FinancialExportFilter? filter,
  }) {
    final result = filter == null
        ? List<TransactionRecord>.from(transactions)
        : transactions.where(filter.matches).toList();
    result.sort((a, b) => a.date.compareTo(b.date));
    return result;
  }

  /// Exports filtered transactions as RFC-4180 CSV text.
  static String exportTransactionsCsv(
    List<TransactionRecord> transactions, {
    FinancialExportFilter? filter,
    String currency = 'MYR',
  }) {
    final rows = filterTransactions(transactions, filter: filter);
    final buffer = StringBuffer();
    buffer.writeln('id,date,type,category,title,account,amount,currency,notes');

    for (final tx in rows) {
      final fields = [
        tx.id,
        _formatDate(tx.date),
        tx.type.name,
        tx.categoryId,
        tx.title,
        tx.accountName ?? tx.accountType ?? '',
        tx.amount.toStringAsFixed(2),
        currency,
        tx.notes ?? '',
      ];
      buffer.writeln(fields.map(escapeCsvCell).join(','));
    }
    return buffer.toString();
  }

  /// Exports transactions, savings goals, and aggregate summary metrics as JSON.
  static String exportFullJson({
    required List<TransactionRecord> transactions,
    List<SavingsGoal> savingsGoals = const [],
    FinancialExportFilter? filter,
    String currency = 'MYR',
    DateTime? exportedAt,
  }) {
    final rows = filterTransactions(transactions, filter: filter);
    final totalIncome = _round2(
      rows
          .where((tx) => tx.isIncome && tx.amount.isFinite && tx.amount > 0)
          .fold(0.0, (sum, tx) => sum + tx.amount),
    );
    final totalExpense = _round2(
      rows
          .where((tx) => tx.isExpense && tx.amount.isFinite && tx.amount > 0)
          .fold(0.0, (sum, tx) => sum + tx.amount),
    );

    final payload = <String, dynamic>{
      'schemaVersion': '1.0.0',
      'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
      'currency': currency,
      'summary': {
        'transactionCount': rows.length,
        'totalIncome': totalIncome,
        'totalExpense': totalExpense,
        'netBalance': _round2(totalIncome - totalExpense),
        'savingsGoalCount': savingsGoals.length,
      },
      'transactions': rows.map((tx) => tx.toJson()).toList(),
      'savingsGoals': savingsGoals.map((goal) => goal.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Exports a concise Markdown financial digest suitable for archiving or notes.
  static String exportMarkdownDigest({
    required List<TransactionRecord> transactions,
    List<SavingsGoal> savingsGoals = const [],
    FinancialExportFilter? filter,
    String currency = 'RM',
  }) {
    final rows = filterTransactions(transactions, filter: filter);
    final totalIncome = _round2(
      rows
          .where((tx) => tx.isIncome && tx.amount.isFinite && tx.amount > 0)
          .fold(0.0, (sum, tx) => sum + tx.amount),
    );
    final totalExpense = _round2(
      rows
          .where((tx) => tx.isExpense && tx.amount.isFinite && tx.amount > 0)
          .fold(0.0, (sum, tx) => sum + tx.amount),
    );
    final net = _round2(totalIncome - totalExpense);

    final buffer = StringBuffer();
    buffer.writeln('# FinWise Financial Export Digest');
    buffer.writeln();
    buffer.writeln('- **Transactions:** ${rows.length}');
    buffer.writeln('- **Total Income:** $currency ${totalIncome.toStringAsFixed(2)}');
    buffer.writeln('- **Total Expense:** $currency ${totalExpense.toStringAsFixed(2)}');
    buffer.writeln('- **Net Balance:** $currency ${net.toStringAsFixed(2)}');
    buffer.writeln();
    if (rows.isNotEmpty) {
      buffer.writeln('| Date | Type | Category | Title | Amount |');
      buffer.writeln('|---|---|---|---|---:|');
      for (final tx in rows) {
        final safeTitle = tx.title.replaceAll('|', '\\|');
        buffer.writeln(
          '| ${_formatDate(tx.date)} | ${tx.type.name} | ${tx.categoryId} | $safeTitle | $currency ${tx.amount.toStringAsFixed(2)} |',
        );
      }
      buffer.writeln();
    }
    if (savingsGoals.isNotEmpty) {
      buffer.writeln('## Savings Goals');
      for (final g in savingsGoals) {
        buffer.writeln(
          '- **${g.goalName}:** $currency ${g.currentSavedAmount.toStringAsFixed(2)} / $currency ${g.targetAmount.toStringAsFixed(2)} (${g.completionPercentage.toStringAsFixed(1)}%)',
        );
      }
    }
    return buffer.toString();
  }
}
