import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/theme/app_theme.dart';
import 'package:finwise_app/widgets/goal_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-181: GoalCard UX improvements', () {
    testWidgets('shows days-remaining badge, daily saving pace hint, and inline Add Deposit CTA',
        (WidgetTester tester) async {
      final now = DateTime.now();
      final target = DateTime(now.year, now.month, now.day).add(const Duration(days: 10));
      int deposits = 0;
      int edits = 0;

      final goal = SavingsGoal(
        id: 'g-ux-1',
        userId: 'u1',
        goalName: 'Emergency Fund',
        targetAmount: 1000.0,
        currentSavedAmount: 500.0,
        targetDate: target,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: GoalCard(
                goal: goal,
                onDeposit: () => deposits++,
                onEdit: () => edits++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('10 days left'), findsOneWidget);
      expect(find.text('Save RM 50.00/day to stay on track'), findsOneWidget);
      expect(find.byKey(const Key('goal_inline_deposit_g-ux-1')), findsOneWidget);

      await tester.tap(find.byKey(const Key('goal_inline_deposit_g-ux-1')));
      await tester.tap(find.byKey(const Key('goal_inline_edit_g-ux-1')));
      expect(deposits, 1);
      expect(edits, 1);
    });

    testWidgets('renders cleanly in dark mode and 320px narrow viewport without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final now = DateTime.now();
      final goal = SavingsGoal(
        id: 'g-ux-2',
        userId: 'u1',
        goalName: 'Very Long Laptop & Productivity Hardware Upgrade Goal',
        targetAmount: 3000.0,
        currentSavedAmount: 3250.0,
        targetDate: now.add(const Duration(days: 20)),
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: GoalCard(goal: goal, onDeposit: () {}, onEdit: () {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('OVERFUNDED'), findsOneWidget);
      expect(find.text('+RM 250.00'), findsOneWidget);
      expect(find.text('Goal achieved! 🎉'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
