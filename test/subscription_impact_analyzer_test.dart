import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/models/subscription_impact_analyzer.dart';
import 'package:finwise_app/models/transaction_record.dart';

void main() {
  TransactionRecord makeSub(String id, String title, double amount, DateTime date) {
    return TransactionRecord(
      id: id,
      userId: 'user-1',
      title: title,
      amount: amount,
      type: TransactionType.expense,
      categoryId: 'entertainment',
      date: date,
    );
  }

  group('AIO-229: SubscriptionImpactAnalyzer', () {
    test('detects subscriptions, computes budget share and 5-year compounded impact', () {
      final txs = [
        makeSub('1', 'Netflix Standard', 45.0, DateTime(2026, 12, 1)),
        makeSub('2', 'Spotify Premium', 15.9, DateTime(2026, 12, 3)),
        makeSub('3', 'Anytime Fitness Gym', 189.1, DateTime(2026, 12, 5)),
        makeSub('4', 'Nasi Lemak', 7.0, DateTime(2026, 12, 6)),
      ];

      final report = SubscriptionImpactAnalyzer.analyze(txs, monthlyBudget: 2500.0);
      expect(report.hasSubscriptions, isTrue);
      expect(report.subscriptions.length, 3);
      expect(report.monthlyTotal, 250.0);
      expect(report.annualTotal, 3000.0);
      expect(report.budgetSharePercent, 10.0);
      expect(report.fiveYearOpportunityCost, greaterThan(15000.0));

      final sim = report.simulateCancellation({'netflix standard', 'spotify premium'});
      expect(sim.monthlySaved, 60.9);
      expect(sim.annualSaved, 730.8);
      expect(sim.fiveYearSaved, greaterThan(3654.0));
    });

    test('handles empty transactions without error', () {
      final empty = SubscriptionImpactAnalyzer.analyze(const []);
      expect(empty.hasSubscriptions, isFalse);
      expect(empty.monthlyTotal, 0);
      expect(empty.fiveYearOpportunityCost, 0);
    });
  });
}
