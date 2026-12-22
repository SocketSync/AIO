import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/services/purchase_insights_aggregator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final anchorNow = DateTime(2026, 12, 18, 12, 0);

  TransactionRecord tx({
    required String id,
    required String title,
    required double amount,
    TransactionType type = TransactionType.expense,
    String categoryId = 'food_dining',
    required DateTime date,
  }) {
    return TransactionRecord(
      id: id,
      userId: 'u1',
      title: title,
      amount: amount,
      type: type,
      categoryId: categoryId,
      date: date,
    );
  }

  group('AIO-50: PurchaseInsightsAggregator', () {
    test('filters strictly to trailing 14-day expenses and excludes income and stale entries', () {
      final summary = PurchaseInsightsAggregator.aggregate([
        tx(id: '1', title: 'Salary', amount: 4000, type: TransactionType.income, categoryId: 'salary', date: anchorNow.subtract(const Duration(days: 2))),
        tx(id: '2', title: 'Old Dinner', amount: 80, date: anchorNow.subtract(const Duration(days: 15))),
        tx(id: '3', title: 'Future Coffee', amount: 12, date: anchorNow.add(const Duration(days: 1))),
        tx(id: '4', title: 'ZUS Coffee', amount: 14.50, categoryId: 'food_dining', date: anchorNow.subtract(const Duration(days: 1))),
        tx(id: '5', title: 'ZUS Coffee', amount: 13.50, categoryId: 'food_dining', date: anchorNow.subtract(const Duration(days: 3))),
        tx(id: '6', title: 'Grab Ride', amount: 28.00, categoryId: 'transport', date: anchorNow.subtract(const Duration(days: 5))),
      ], now: anchorNow);

      expect(summary.transactionCount, 3);
      expect(summary.totalSpent, 56.00);
      expect(summary.dailyAverage, 4.00);
      expect(summary.categoryTrends, hasLength(2));
      expect(summary.categoryTrends.first.categoryId, 'food_dining');
      expect(summary.categoryTrends.first.total, 28.00);
      expect(summary.categoryTrends.first.sharePercent, 50.0);
      expect(summary.repeatMerchants.map((m) => m.merchant), ['ZUS Coffee']);
      expect(summary.repeatMerchants.first.count, 2);
    });

    test('handles empty transaction lists safely without NaN', () {
      final summary = PurchaseInsightsAggregator.aggregate(const [], now: anchorNow);

      expect(summary.transactionCount, 0);
      expect(summary.totalSpent, 0.0);
      expect(summary.dailyAverage, 0.0);
      expect(summary.categoryTrends, isEmpty);
      expect(summary.repeatMerchants, isEmpty);

      final prompt = PurchaseInsightsAggregator.buildStructuredPrompt(summary);
      expect(prompt, contains('RM 0.00'));
      expect(prompt, contains('0 expenses'));
    });

    test('serializes payload and formats prompt with repeat merchant highlights', () {
      final summary = PurchaseInsightsAggregator.aggregate([
        tx(id: '1', title: 'Jaya Grocer', amount: 140.00, categoryId: 'groceries', date: anchorNow.subtract(const Duration(days: 2))),
        tx(id: '2', title: 'Jaya Grocer', amount: 70.00, categoryId: 'groceries', date: anchorNow.subtract(const Duration(days: 6))),
      ], now: anchorNow);

      final payload = summary.toPayload(currency: 'USD');
      expect(payload['currency'], 'USD');
      expect(payload['totalSpent'], 210.0);
      expect((payload['repeatMerchants'] as List).length, 1);

      final prompt = PurchaseInsightsAggregator.buildStructuredPrompt(summary, currency: 'USD');
      expect(prompt, contains('USD 210.00'));
      expect(prompt, contains('Jaya Grocer: 2x'));
    });
  });
}
