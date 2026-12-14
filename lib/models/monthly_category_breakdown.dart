import 'transaction_record.dart';

class MonthlyCategoryTotal {
  final String categoryId;
  final double amount;
  final double percentage;

  const MonthlyCategoryTotal({
    required this.categoryId,
    required this.amount,
    required this.percentage,
  });
}

class MonthlyCategoryBreakdown {
  static List<MonthlyCategoryTotal> fromTransactions(
    Iterable<TransactionRecord> transactions,
    DateTime month,
  ) {
    final totals = <String, double>{};
    for (final transaction in transactions) {
      if (transaction.type != TransactionType.expense ||
          transaction.date.year != month.year ||
          transaction.date.month != month.month) {
        continue;
      }
      totals.update(
        transaction.categoryId,
        (amount) => amount + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    final totalExpenses =
        totals.values.fold<double>(0, (sum, amount) => sum + amount);
    final breakdown = totals.entries
        .map(
          (entry) => MonthlyCategoryTotal(
            categoryId: entry.key,
            amount: entry.value,
            percentage: totalExpenses > 0 ? entry.value / totalExpenses : 0,
          ),
        )
        .toList()
      ..sort((a, b) {
        final byAmount = b.amount.compareTo(a.amount);
        return byAmount != 0 ? byAmount : a.categoryId.compareTo(b.categoryId);
      });

    return breakdown;
  }
}
