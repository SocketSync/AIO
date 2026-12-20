import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/services/cash_flow_forecasting_engine.dart';

void main() {
  const engine = CashFlowForecastingEngine();
  final asOf = DateTime(2026, 1, 1);

  TransactionRecord transaction({
    required String id,
    required double amount,
    required TransactionType type,
    required DateTime date,
  }) {
    return TransactionRecord(
      id: id,
      userId: 'user',
      title: id,
      amount: amount,
      type: type,
      categoryId: 'other',
      date: date,
    );
  }

  test('returns an immutable empty forecast without transaction history', () {
    final points = engine.forecast(const [], asOf: asOf);

    expect(points, isEmpty);
    expect(
      () => points.add(
        ForecastDataPoint(
          date: DateTime(2026, 1, 1),
          balance: 0,
          upperBound: 0,
          lowerBound: 0,
          isForecast: false,
          hasRecurring: false,
        ),
      ),
      throwsUnsupportedError,
    );
  });

  test('keeps bounds finite for flat daily balances', () {
    final points = engine.forecast(
      [
        transaction(
          id: 'income',
          amount: 100,
          type: TransactionType.income,
          date: asOf,
        ),
        transaction(
          id: 'expense',
          amount: 100,
          type: TransactionType.expense,
          date: asOf,
        ),
      ],
      asOf: asOf,
      horizonDays: 2,
    );

    expect(points, hasLength(3));
    expect(points.last.balance, 0);
    expect(points.last.lowerBound.isFinite, isTrue);
    expect(points.last.upperBound.isFinite, isTrue);
    expect(points.last.lowerBound, points.last.balance);
    expect(points.last.upperBound, points.last.balance);
  });

  test('deducts a scheduled recurring expense on its due date', () {
    final points = engine.forecast(
      [
        transaction(
          id: 'opening',
          amount: 1000,
          type: TransactionType.income,
          date: asOf,
        ),
      ],
      recurringItems: [
        RecurringCashFlow(
          name: 'Rent',
          amount: 250,
          type: TransactionType.expense,
          firstDueDate: DateTime(2026, 1, 2),
          recurrence: CashFlowRecurrence.monthly,
        ),
      ],
      asOf: asOf,
      horizonDays: 2,
    );

    expect(points[1].date, DateTime(2026, 1, 2));
    expect(points[1].balance, 750);
    expect(points[1].hasRecurring, isTrue);
    expect(points[2].balance, 750);
    expect(points[2].hasRecurring, isFalse);
  });

  test('builds actual daily balances and expanding confidence bounds', () {
    final points = engine.forecast(
      [
        transaction(
          id: 'one',
          amount: 100,
          type: TransactionType.income,
          date: DateTime(2025, 12, 30),
        ),
        transaction(
          id: 'two',
          amount: 20,
          type: TransactionType.expense,
          date: DateTime(2025, 12, 31),
        ),
      ],
      asOf: asOf,
      horizonDays: 2,
    );

    expect(points.take(3).map((point) => point.balance), [100, 80, 80]);
    const dailyMean = 80 / 3;
    final dailySigma = math.sqrt(
      (math.pow(100 - dailyMean, 2) +
              math.pow(-20 - dailyMean, 2) +
              math.pow(0 - dailyMean, 2)) /
          3,
    );
    expect(
      points[3].upperBound - points[3].balance,
      closeTo(1.28 * dailySigma, 0.001),
    );
    expect(
      points[4].upperBound - points[4].balance,
      closeTo(
        (points[3].upperBound - points[3].balance) * 1.41421356237,
        0.001,
      ),
    );
    expect(points[3].upperBound, greaterThan(points[3].balance));
  });
}
