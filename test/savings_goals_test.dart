import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/screens/budgets_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/services/savings_goal_service.dart';
import 'package:finwise_app/widgets/goal_card.dart';

void main() {
  test('AIO-109: SavingsGoalProvider supports full CRUD lifecycle, validation, and XSS sanitization', () async {
    final service = SavingsGoalService.inMemory();
    final provider = SavingsGoalProvider(service: service);

    await provider.fetchGoals('user_goals_1');
    expect(provider.goals, isEmpty);

    // Reject invalid inputs
    final badNameErr = await provider.addGoal(
      goalName: '<>',
      targetAmount: 1000,
      targetDate: DateTime.now().add(const Duration(days: 30)),
    );
    expect(badNameErr, isNotNull);

    final badTargetErr = await provider.addGoal(
      goalName: 'Valid Goal',
      targetAmount: 0,
      targetDate: DateTime.now().add(const Duration(days: 30)),
    );
    expect(badTargetErr, isNotNull);

    final pastDateErr = await provider.addGoal(
      goalName: 'Past Goal',
      targetAmount: 500,
      targetDate: DateTime.now().subtract(const Duration(days: 1)),
    );
    expect(pastDateErr, isNotNull);

    // Create goal with XSS payload stripped
    final addErr = await provider.addGoal(
      goalName: '<script>Laptop Fund</script>',
      targetAmount: 1000,
      currentSavedAmount: 200,
      targetDate: DateTime.now().add(const Duration(days: 60)),
    );
    expect(addErr, isNull);
    expect(provider.goals.length, 1);
    final created = provider.goals.first;
    expect(created.goalName, 'scriptLaptop Fund/script');
    expect(created.status, GoalStatus.inProgress);

    // Update goal
    final updateErr = await provider.updateGoal(
      goalId: created.id,
      goalName: 'MacBook Pro Fund',
      targetAmount: 1200,
      targetDate: DateTime.now().add(const Duration(days: 90)),
    );
    expect(updateErr, isNull);
    expect(provider.goals.first.goalName, 'MacBook Pro Fund');
    expect(provider.goals.first.targetAmount, 1200);

    // Deposit to completion
    final depErr = await provider.depositToGoal(
      goalId: created.id,
      depositAmount: 1000,
    );
    expect(depErr, isNull);
    expect(provider.goals.first.status, GoalStatus.completed);
    expect(provider.completedGoals.length, 1);

    // Delete goal
    final delErr = await provider.deleteGoal(created.id);
    expect(delErr, isNull);
    expect(provider.goals, isEmpty);
  });

  testWidgets('AIO-109: BudgetsScreen Goals tab filters by In Progress / Completed / Overdue and renders GoalCard actions', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );
    final uid = AuthService().currentUser!.id;
    final memService = SavingsGoalService.inMemory();
    final now = DateTime.now();

    await memService.createSavingsGoal(
      userId: uid,
      goalName: 'Active Trip',
      targetAmount: 2000,
      currentSavedAmount: 500,
      targetDate: now.add(const Duration(days: 30)),
    );
    await memService.createSavingsGoal(
      userId: uid,
      goalName: 'Completed Emergency',
      targetAmount: 1000,
      currentSavedAmount: 1200,
      targetDate: now.add(const Duration(days: 15)),
    );
    final overdueBase = await memService.createSavingsGoal(
      userId: uid,
      goalName: 'Overdue Camera',
      targetAmount: 1500,
      currentSavedAmount: 200,
      targetDate: now.add(const Duration(days: 5)),
    );
    await memService.updateSavingsGoal(
      goalId: overdueBase.id,
      userId: uid,
      goalName: 'Overdue Camera',
      targetAmount: 1500,
      targetDate: now.subtract(const Duration(days: 5)),
    );

    final provider = SavingsGoalProvider(service: memService);
    await provider.fetchGoals(uid);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: AuthService()),
          ChangeNotifierProvider<SavingsGoalProvider>.value(value: provider),
        ],
        child: const MaterialApp(
          home: BudgetsScreen(initialTab: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GoalCard), findsNWidgets(3));
    expect(find.text('Active Trip'), findsOneWidget);
    expect(find.text('Completed Emergency'), findsOneWidget);
    expect(find.text('Overdue Camera'), findsOneWidget);

    // Filter to Completed
    await tester.tap(find.textContaining('Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.byType(GoalCard), findsOneWidget);
    expect(find.text('Completed Emergency'), findsOneWidget);

    // Filter to Overdue
    await tester.tap(find.textContaining('Overdue (1)'));
    await tester.pumpAndSettle();
    expect(find.byType(GoalCard), findsOneWidget);
    expect(find.text('Overdue Camera'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
