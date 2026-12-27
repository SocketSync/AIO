import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/services/unusual_spending_detector.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionRecord _tx({
  required String id,
  required String title,
  required double amount,
  TransactionType type = TransactionType.expense,
  String categoryId = 'food_dining',
  DateTime? date,
}) {
  return TransactionRecord(
    id: id,
    userId: 'u_anom',
    title: title,
    amount: amount,
    type: type,
    categoryId: categoryId,
    date: date ?? DateTime(2026, 12, 20),
  );
}

void main() {
  group('AIO-224: UnusualSpendingDetector', () {
    test('flags category spike against peer median and ignores normal entries', () {
      final records = [
        _tx(id: '1', title: 'Lunch A', amount: 18.0, date: DateTime(2026, 12, 1)),
        _tx(id: '2', title: 'Lunch B', amount: 20.0, date: DateTime(2026, 12, 2)),
        _tx(id: '3', title: 'Lunch C', amount: 22.0, date: DateTime(2026, 12, 3)),
        _tx(id: '4', title: 'Fine Dining', amount: 180.0, date: DateTime(2026, 12, 4)),
        _tx(id: 'inc', title: 'Salary', amount: 5000.0, type: TransactionType.income),
      ];

      final anomalies = UnusualSpendingDetector.detect(records);
      expect(anomalies.length, 1);
      expect(anomalies.first.type, AnomalyType.categorySpike);
      expect(anomalies.first.transaction.id, '4');
      expect(anomalies.first.baselineAmount, 20.0);
      expect(anomalies.first.ratioToBaseline, 9.0);
    });

    test('detects duplicate same-day identical charges', () {
      final day = DateTime(2026, 12, 18);
      final records = [
        _tx(id: 'd1', title: 'GrabCar', amount: 16.5, categoryId: 'transport', date: day),
        _tx(id: 'd2', title: '  grabcar ', amount: 16.5, categoryId: 'transport', date: day),
      ];

      final anomalies = UnusualSpendingDetector.detect(records);
      expect(anomalies.any((a) => a.type == AnomalyType.duplicateCharge && a.transaction.id == 'd2'), isTrue);
    });

    test('returns empty list for normal balanced spending and income-only ledgers', () {
      final normal = [
        _tx(id: '1', title: 'Cafe A', amount: 15.0, date: DateTime(2026, 12, 1)),
        _tx(id: '2', title: 'Cafe B', amount: 17.0, date: DateTime(2026, 12, 2)),
        _tx(id: '3', title: 'Cafe C', amount: 18.0, date: DateTime(2026, 12, 3)),
        _tx(id: '4', title: 'Cafe D', amount: 19.0, date: DateTime(2026, 12, 4)),
      ];
      expect(UnusualSpendingDetector.detect(normal), isEmpty);

      final incomeOnly = [
        _tx(id: 's', title: 'Bonus', amount: 8000.0, type: TransactionType.income),
      ];
      expect(UnusualSpendingDetector.detect(incomeOnly), isEmpty);
    });

    test('flags standalone large single expense exceeding threshold', () {
      final records = [
        _tx(id: 'big', title: 'Flight Ticket', amount: 950.0, categoryId: 'travel'),
      ];
      final anomalies = UnusualSpendingDetector.detect(records, largeExpenseThreshold: 500.0);
      expect(anomalies.length, 1);
      expect(anomalies.first.type, AnomalyType.largeSingleExpense);
      expect(anomalies.first.transaction.id, 'big');
    });
  });
}
