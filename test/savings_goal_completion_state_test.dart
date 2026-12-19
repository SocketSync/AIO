import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/screens/budgets_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/widgets/goal_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _SeededGoalsProvider extends SavingsGoalProvider {
  final List<SavingsGoal> seeded;
  _SeededGoalsProvider(this.seeded);

  @override
  List<SavingsGoal> get goals => seeded;

  @override
  List<SavingsGoal> get completedGoals =>
      seeded.where((g) => g.isCompleted).toList();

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
  group('AIO-182: Savings goal completion state', () {
    test('SavingsGoal computes completed, isOverfunded, and overfundedAmount accurately', () {
      final now = DateTime.now();
      final exact = SavingsGoal(
        id: 'g-1',
        userId: 'u-1',
        goalName: 'Laptop',
        targetAmount: 2000.0,
        currentSavedAmount: 2000.0,
        targetDate: now.subtract(const Duration(days: 5)), // Completed beats overdue
        createdAt: now,
        updatedAt: now,
      );
      expect(exact.status, GoalStatus.completed);
      expect(exact.isCompleted, isTrue);
      expect(exact.isOverdue, isFalse);
      expect(exact.isOverfunded, isFalse);
      expect(exact.remainingAmount, 0.0);
      expect(exact.completionPercentage, 100.0);

      final overfunded = exact.copyWith(currentSavedAmount: 2350.0);
      expect(overfunded.isOverfunded, isTrue);
      expect(overfunded.overfundedAmount, 350.0);
      expect(overfunded.completionPercentage, 100.0);
    });

    testWidgets('GoalCard renders trophy, achievement banner, and overfunded bonus without deposit CTA',
        (WidgetTester tester) async {
      final now = DateTime.now();
      final goal = SavingsGoal(
        id: 'g-comp',
        userId: 'u-1',
        goalName: 'Japan Trip',
        targetAmount: 5000.0,
        currentSavedAmount: 5400.0,
        targetDate: now.add(const Duration(days: 15)),
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GoalCard(goal: goal, onDeposit: () {}, onEdit: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('✓ Completed'), findsOneWidget);
      expect(find.text('Goal achieved! 🎉'), findsOneWidget);
      expect(find.text('+RM 400.00 extra saved beyond target'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Add Deposit'), findsNothing);
    });

    testWidgets('BudgetsScreen Completed filter chip isolates completed goals',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final now = DateTime.now();
      final seededProvider = _SeededGoalsProvider([
        SavingsGoal(
          id: 'g-active',
          userId: 'u-1',
          goalName: 'Active Emergency Goal',
          targetAmount: 1000.0,
          currentSavedAmount: 200.0,
          targetDate: now.add(const Duration(days: 30)),
          createdAt: now,
          updatedAt: now,
        ),
        SavingsGoal(
          id: 'g-done',
          userId: 'u-1',
          goalName: 'Completed Phone Goal',
          targetAmount: 1500.0,
          currentSavedAmount: 1500.0,
          targetDate: now.add(const Duration(days: 10)),
          createdAt: now,
          updatedAt: now,
        ),
      ]);
      addTearDown(seededProvider.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthService>.value(value: AuthService()),
            ChangeNotifierProvider<SavingsGoalProvider>.value(
                value: seededProvider),
          ],
          child: const MaterialApp(home: BudgetsScreen(initialTab: 1)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 Active'), findsOneWidget);
      expect(find.text('1 Completed'), findsOneWidget);
      expect(find.text('Active Emergency Goal'), findsOneWidget);
      expect(find.text('Completed Phone Goal'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Completed'));
      await tester.pumpAndSettle();

      expect(find.text('Completed Phone Goal'), findsOneWidget);
      expect(find.text('Active Emergency Goal'), findsNothing);
    });
  });
}
