import 'dart:math' as math;

import '../models/transaction_record.dart';

enum CashFlowRecurrence { daily, weekly, monthly, yearly }

class RecurringCashFlow {
  final String name;
  final double amount;
  final TransactionType type;
  final DateTime firstDueDate;
  final CashFlowRecurrence recurrence;
  final List<String> sourceTransactionIds;

  RecurringCashFlow({
    required this.name,
    required this.amount,
    required this.type,
    required this.firstDueDate,
    required this.recurrence,
    List<String> sourceTransactionIds = const [],
  }) : sourceTransactionIds = List.unmodifiable(sourceTransactionIds) {
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'Must be finite and positive');
    }
  }
}

class ForecastDataPoint {
  final DateTime date;
  final double balance;
  final double upperBound;
  final double lowerBound;
  final bool isForecast;
  final bool hasRecurring;

  const ForecastDataPoint({
    required this.date,
    required this.balance,
    required this.upperBound,
    required this.lowerBound,
    required this.isForecast,
    required this.hasRecurring,
  });
}

class CashFlowForecastingEngine {
  const CashFlowForecastingEngine();

  static const double defaultConfidenceZ = 1.28;

  List<ForecastDataPoint> forecast(
    List<TransactionRecord> transactions, {
    List<RecurringCashFlow> recurringItems = const [],
    DateTime? asOf,
    int horizonDays = 30,
    double confidenceZ = defaultConfidenceZ,
  }) {
    if (horizonDays < 0) {
      throw ArgumentError.value(horizonDays, 'horizonDays', 'Cannot be negative');
    }
    if (!confidenceZ.isFinite || confidenceZ < 0) {
      throw ArgumentError.value(
        confidenceZ,
        'confidenceZ',
        'Must be finite and non-negative',
      );
    }

    final today = _dateOnly(asOf ?? DateTime.now());
    final historical = transactions
        .where(
          (transaction) =>
              transaction.amount.isFinite &&
              transaction.amount >= 0 &&
              !_dateOnly(transaction.date).isAfter(today),
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (historical.isEmpty) return const [];

    final recurringTransactionIds = recurringItems
        .expand((item) => item.sourceTransactionIds)
        .toSet();
    final dailyActualChanges = <DateTime, double>{};
    final dailyDiscretionaryChanges = <DateTime, double>{};
    for (final transaction in historical) {
      final date = _dateOnly(transaction.date);
      final amount = transaction.isIncome
          ? transaction.amount
          : -transaction.amount;
      dailyActualChanges.update(
        date,
        (value) => value + amount,
        ifAbsent: () => amount,
      );
      if (!recurringTransactionIds.contains(transaction.id)) {
        dailyDiscretionaryChanges.update(
          date,
          (value) => value + amount,
          ifAbsent: () => amount,
        );
      }
    }

    final firstDate = _dateOnly(historical.first.date);
    final historyLength = today.difference(firstDate).inDays + 1;
    final discretionaryDailyValues = List<double>.generate(
      historyLength,
      (index) =>
          dailyDiscretionaryChanges[
              firstDate.add(Duration(days: index))] ??
          0,
      growable: false,
    );
    final mean = discretionaryDailyValues.isEmpty
        ? 0.0
        : discretionaryDailyValues.reduce((a, b) => a + b) /
            discretionaryDailyValues.length;
    final variance = discretionaryDailyValues.isEmpty
        ? 0.0
        : discretionaryDailyValues
                .map((value) => math.pow(value - mean, 2))
                .reduce((a, b) => a + b) /
            discretionaryDailyValues.length;
    final dailySigma = math.sqrt(variance);

    var balance = 0.0;
    final points = <ForecastDataPoint>[];
    for (var index = 0; index < historyLength; index++) {
      final date = firstDate.add(Duration(days: index));
      balance += dailyActualChanges[date] ?? 0;
      points.add(ForecastDataPoint(
        date: date,
        balance: balance,
        upperBound: balance,
        lowerBound: balance,
        isForecast: false,
        hasRecurring: false,
      ));
    }

    for (var day = 1; day <= horizonDays; day++) {
      final date = today.add(Duration(days: day));
      var hasRecurring = false;
      for (final item in recurringItems) {
        if (_isDueOn(date, item)) {
          balance += item.type == TransactionType.income
              ? item.amount
              : -item.amount;
          hasRecurring = true;
        }
      }
      final margin = confidenceZ * dailySigma * math.sqrt(day);
      points.add(ForecastDataPoint(
        date: date,
        balance: balance,
        upperBound: balance + margin,
        lowerBound: balance - margin,
        isForecast: true,
        hasRecurring: hasRecurring,
      ));
    }

    return List.unmodifiable(points);
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool _isDueOn(DateTime date, RecurringCashFlow item) {
    final firstDue = _dateOnly(item.firstDueDate);
    if (date.isBefore(firstDue)) return false;
    final daysSinceFirst = date.difference(firstDue).inDays;
    switch (item.recurrence) {
      case CashFlowRecurrence.daily:
        return true;
      case CashFlowRecurrence.weekly:
        return daysSinceFirst % DateTime.daysPerWeek == 0;
      case CashFlowRecurrence.monthly:
        final monthsSinceFirst =
            (date.year - firstDue.year) * 12 + date.month - firstDue.month;
        final lastDay = DateTime(date.year, date.month + 1, 0).day;
        return date.day == math.min(firstDue.day, lastDay) &&
            monthsSinceFirst >= 0;
      case CashFlowRecurrence.yearly:
        final lastDay = DateTime(date.year, firstDue.month + 1, 0).day;
        return date.month == firstDue.month &&
            date.day == math.min(firstDue.day, lastDay);
    }
  }
}
