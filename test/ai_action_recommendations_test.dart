import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/services/ai_action_recommendation_engine.dart';
import 'package:finwise_app/widgets/ai_action_recommendations_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionRecord _tx(String id, String title, double amount, String category) {
  return TransactionRecord(
    id: id,
    userId: 'u_rec',
    title: title,
    amount: amount,
    type: TransactionType.expense,
    categoryId: category,
    date: DateTime(2026, 12, 20),
  );
}

void main() {
  group('AIO-231: AiActionRecommendationEngine', () {
    test('ranks budget overrun high, includes category cap, repeat merchant, and goal allocation', () {
      final txs = [
        _tx('1', 'ZUS Coffee', 15, 'food_dining'),
        _tx('2', 'ZUS Coffee', 15, 'food_dining'),
        _tx('3', 'ZUS Coffee', 20, 'food_dining'),
        _tx('4', 'Rent Payment', 1200, 'bills_utilities'),
      ];
      final goal = SavingsGoal(
        id: 'g1',
        userId: 'u_rec',
        goalName: 'Emergency Fund',
        targetAmount: 3000,
        currentSavedAmount: 600,
        targetDate: DateTime(2027, 6, 1),
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      );

      final recs = AiActionRecommendationEngine.generate(
        transactions: txs,
        monthlyBudget: 1000,
        goals: [goal],
      );

      expect(recs.first.id, 'budget_overrun_trim');
      expect(recs.first.priority, RecommendationPriority.high);
      expect(recs.first.estimatedMonthlySavings, 250.0);
      expect(recs.any((r) => r.id == 'cap_top_category_bills_utilities'), isTrue);
      expect(recs.any((r) => r.id == 'consolidate_repeat_merchant'), isTrue);
      expect(recs.any((r) => r.id == 'fund_goal_g1'), isTrue);
    });
  });

  group('AIO-231: AiActionRecommendationsList widget', () {
    testWidgets('renders recommendations and triggers onApply and onDismiss callbacks', (tester) async {
      AiActionRecommendation? applied;
      AiActionRecommendation? dismissed;
      const sample = [
        AiActionRecommendation(
          id: 'r1',
          title: 'Trim coffee spending',
          rationale: 'You visited 4 times this month.',
          estimatedMonthlySavings: 40,
          priority: RecommendationPriority.medium,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AiActionRecommendationsList(
              recommendations: sample,
              onApply: (r) => applied = r,
              onDismiss: (r) => dismissed = r,
            ),
          ),
        ),
      );

      expect(find.text('Trim coffee spending'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);

      await tester.tap(find.text('Apply'));
      await tester.tap(find.text('Dismiss'));

      expect(applied?.id, 'r1');
      expect(dismissed?.id, 'r1');
    });
  });
}
