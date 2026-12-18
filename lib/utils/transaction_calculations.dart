import '../models/transaction_record.dart';

/// Pure mathematical aggregation helpers for FinWise transaction ledgers
/// (AIO-196).
class TransactionCalculations {
  static double _round2(double value) => (value * 100).roundToDouble() / 100;

  /// Sums all valid finite positive amounts matching [type].
  static double totalByType(
    Iterable<TransactionRecord> transactions,
    TransactionType type,
  ) {
    var sum = 0.0;
    for (final tx in transactions) {
      if (tx.type != type || !tx.amount.isFinite || tx.amount < 0) continue;
      sum += tx.amount;
    }
    return _round2(sum);
  }

  /// Computes total cash inflow across income transactions.
  static double totalIncome(Iterable<TransactionRecord> transactions) =>
      totalByType(transactions, TransactionType.income);

  /// Computes total cash outflow across expense transactions.
  static double totalExpense(Iterable<TransactionRecord> transactions) =>
      totalByType(transactions, TransactionType.expense);

  /// Computes net balance (`totalIncome - totalExpense`) rounded to 2 decimals.
  static double netBalance(Iterable<TransactionRecord> transactions) =>
      _round2(totalIncome(transactions) - totalExpense(transactions));

  /// Computes savings rate percentage in `[-100, 100]` (`0` when income <= 0).
  static double savingsRatePercent(Iterable<TransactionRecord> transactions) {
    final income = totalIncome(transactions);
    if (income <= 0) return 0;
    final expense = totalExpense(transactions);
    final pct = ((income - expense) / income) * 100;
    return _round2(pct.clamp(-100.0, 100.0));
  }

  /// Groups expense totals by `categoryId`, excluding zero/invalid entries.
  static Map<String, double> groupExpensesByCategory(
    Iterable<TransactionRecord> transactions,
  ) {
    final map = <String, double>{};
    for (final tx in transactions) {
      if (!tx.isExpense || !tx.amount.isFinite || tx.amount <= 0) continue;
      map[tx.categoryId] = _round2((map[tx.categoryId] ?? 0.0) + tx.amount);
    }
    return map;
  }

  /// Filters transactions matching [year] and [month].
  static List<TransactionRecord> filterByMonth(
    Iterable<TransactionRecord> transactions,
    int year,
    int month,
  ) {
    return transactions
        .where((tx) => tx.date.year == year && tx.date.month == month)
        .toList();
  }
}
