import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/screens/budgets_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/widgets/goal_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _OverdueSeededProvider extends SavingsGoalProvider {
  final List<SavingsGoal> seeded;
  _OverdueSeededProvider(this.seeded);

  @override
  List<SavingsGoal> get goals => seeded;

  @override
  List<SavingsGoal> get overdueGoals =>
      seeded.where((g) => g.isOverdue).toList();

  @override
  List<SavingsGoal> get activeGoals =>
      seeded.where((g) => !g.isCompleted).toList();

  @override
  Future<void> fetchGoals(String userId) async {}
}

void main() {
  group('AIO-183: Savings goal overdue state', () {
    test('isOverdueAt and daysOverdueAt compute exact date-boundary overdue counts', () {
      final target = DateTime(2026, 6, 10, 23, 59);
      final goal = SavingsGoal(
        id: 'g-ov-1',
        userId: 'u1',
        goalName: 'Car Insurance',
        targetAmount: 1200.0,
        currentSavedAmount: 800.0,
        targetDate: target,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      // Same calendar day is NOT overdue
      expect(goal.isOverdueAt(DateTime(2026, 6, 10, 12, 0)), isFalse);
      expect(goal.daysOverdueAt(DateTime(2026, 6, 10)), 0);

      // Next day -> 1 day overdue
      expect(goal.isOverdueAt(DateTime(2026, 6, 11)), isTrue);
      expect(goal.daysOverdueAt(DateTime(2026, 6, 11)), 1);

      // 5 days past -> 5 days overdue
      expect(goal.daysOverdueAt(DateTime(2026, 6, 15)), 5);

      // Completed goal past target date is NOT overdue
      final completed = goal.copyWith(currentSavedAmount: 1200.0);
      expect(completed.isOverdueAt(DateTime(2026, 6, 15)), isFalse);
      expect(completed.daysOverdueAt(DateTime(2026, 6, 15)), 0);
    });

    testWidgets('GoalCard overdue state displays days overdue, shortfall, and recovery CTAs',
        (WidgetTester tester) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      int topUps = 0;
      int extendsCount = 0;

      final goal = SavingsGoal(
        id: 'g-ov-card',
        userId: 'u1',
        goalName: 'Road Tax Renewal',
        targetAmount: 500.0,
        currentSavedAmount: 300.0,
        targetDate: today.subtract(const Duration(days: 3)),
        createdAt: today.subtract(const Duration(days: 30)),
        updatedAt: today,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GoalCard(
              goal: goal,
              onDeposit: () => topUps++,
              onEdit: () => extendsCount++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('⚠ Overdue by 3 days'), findsOneWidget);
      expect(
        find.text('Overdue by 3 days • RM 200.00 still needed.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('goal_overdue_topup_g-ov-card')));
      await tester.tap(find.byKey(const Key('goal_overdue_extend_g-ov-card')));
      expect(topUps, 1);
      expect(extendsCount, 1);
    });

    testWidgets('BudgetsScreen displays Overdue pill count when overdue goals exist',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final now = DateTime.now();
      final provider = _OverdueSeededProvider([
        SavingsGoal(
          id: 'g-ov-screen',
          userId: 'u1',
          goalName: 'Tuition Fee',
          targetAmount: 2000.0,
          currentSavedAmount: 1000.0,
          targetDate: now.subtract(const Duration(days: 2)),
          createdAt: now.subtract(const Duration(days: 20)),
          updatedAt: now,
        ),
      ]);
      addTearDown(provider.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthService>.value(value: AuthService()),
            ChangeNotifierProvider<SavingsGoalProvider>.value(value: provider),
          ],
          child: const MaterialApp(home: BudgetsScreen(initialTab: 1)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 Overdue'), findsOneWidget);
    });
  });
}
