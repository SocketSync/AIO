import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/models/subscription_sandbox.dart';
import 'package:finwise_app/screens/simulator_screen.dart';

void main() {
  test(
      'AIO-124: goal projection estimates completion and handles zero targets or contributions',
      () {
    final projection = GoalSavingsProjection.calculate(
      currentSavedAmount: 100,
      targetAmount: 1000,
      monthlyContribution: 450,
      startDate: DateTime(2026, 7, 14),
    );
    expect(projection.monthsToCompletion, 2);
    expect(projection.estimatedCompletionDate, DateTime(2026, 9, 1));
    expect(projection.projectedAmountAtSixMonths, 1000);
    expect(projection.progressFractionAtSixMonths, 1);

    final noContribution = GoalSavingsProjection.calculate(
      currentSavedAmount: 0,
      targetAmount: 1000,
      monthlyContribution: 0,
    );
    expect(noContribution.monthsToCompletion, isNull);
    expect(noContribution.estimatedCompletionDate, isNull);

    final completed = GoalSavingsProjection.calculate(
      currentSavedAmount: 1200,
      targetAmount: 1000,
      monthlyContribution: 50,
    );
    expect(completed.monthsToCompletion, 0);

    final invalidTarget = GoalSavingsProjection.calculate(
      currentSavedAmount: 0,
      targetAmount: 0,
      monthlyContribution: 50,
    );
    expect(invalidTarget.progressFractionAtSixMonths, 0);
    expect(invalidTarget.projectedAmountAtSixMonths, 0);
    expect(invalidTarget.monthsToCompletion, isNull);
    expect(invalidTarget.estimatedCompletionDate, isNull);
  });

  test(
      'AIO-125: SubscriptionSandboxCalculator accurately updates 6-month projection and validates inputs',
      () {
    final defaults = SubscriptionSandboxCalculator.defaultSubscriptions();
    final baseline = SubscriptionSandboxCalculator.calculate(
      savingsPct: 25,
      diningCutPct: 20,
      subscriptions: defaults,
    );
    // Gym active: 89/mo. Gain = (10%*1500) + (20%*480) = 150 + 96 = 246/mo; net = 157/mo; 6mo = 942
    expect(baseline.recurringDeduction, 89.0);
    expect(baseline.total6MoDelta, closeTo(942.0, 0.01));
    expect(baseline.simulated6MoTotal, closeTo(4842.0, 0.01));

    // Turn off Gym -> recurring drops to 0, net increases by 89*6 = 534
    final gymOff = defaults
        .map((s) => s.id == 'gym' ? s.copyWith(isActive: false) : s)
        .toList();
    final afterGymOff = SubscriptionSandboxCalculator.calculate(
      savingsPct: 25,
      diningCutPct: 20,
      subscriptions: gymOff,
    );
    expect(afterGymOff.recurringDeduction, 0.0);
    expect(afterGymOff.simulated6MoTotal, closeTo(5376.0, 0.01));

    // Add custom Spotify RM 20/mo -> total drops by 120 over 6 months
    final withSpotify = [
      ...gymOff,
      const SimulatedSubscription(
        id: 'spotify',
        name: 'Spotify',
        monthlyCost: 20.0,
        isActive: true,
        isCustom: true,
      ),
    ];
    final afterSpotify = SubscriptionSandboxCalculator.calculate(
      savingsPct: 25,
      diningCutPct: 20,
      subscriptions: withSpotify,
    );
    expect(afterSpotify.recurringDeduction, 20.0);
    expect(afterSpotify.simulated6MoTotal, closeTo(5256.0, 0.01));

    // Validation & sanitization
    expect(SubscriptionSandboxCalculator.validateCustomSubscription('<>', '20'),
        isNotNull);
    expect(
        SubscriptionSandboxCalculator.validateCustomSubscription(
            'Spotify', '0'),
        isNotNull);
    expect(
        SubscriptionSandboxCalculator.validateCustomSubscription(
            'Spotify', '19.90'),
        isNull);
    expect(
        SubscriptionSandboxCalculator.sanitizeName('<b>Music</b>'), 'bMusic/b');
  });

  testWidgets(
      'AIO-125: SimulatorScreen toggles, adds, disables, and removes custom subscriptions dynamically',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(home: SimulatorScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('goalSavingsProjection')), findsOneWidget);
    expect(find.byKey(const Key('noSavingsGoalProjection')), findsOneWidget);
    expect(find.text('-RM 89/mo'), findsOneWidget);

    // Toggle Gym Sub off
    await tester.tap(find.text('Gym Sub'));
    await tester.pumpAndSettle();
    expect(find.text('-RM 0/mo'), findsOneWidget);

    // Invalid empty submit shows inline validation error
    await tester.ensureVisible(find.byKey(const Key('addCustomSubButton')));
    await tester.tap(find.byKey(const Key('addCustomSubButton')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a subscription name.'), findsOneWidget);

    // Add custom subscription Spotify @ RM 20/mo
    await tester.enterText(
        find.byKey(const Key('customSubNameField')), 'Spotify');
    await tester.enterText(find.byKey(const Key('customSubCostField')), '20');
    await tester.tap(find.byKey(const Key('addCustomSubButton')));
    await tester.pumpAndSettle();

    expect(find.text('-RM 20/mo'), findsOneWidget);
    expect(find.textContaining('Spotify (RM 20.00/mo)'), findsOneWidget);

    // Toggle custom subscription off -> -RM 0/mo
    await tester.tap(find.byKey(const Key('toggleCustomSub_custom_1')));
    await tester.pumpAndSettle();
    expect(find.text('-RM 0/mo'), findsOneWidget);

    // Remove custom subscription
    await tester.tap(find.byKey(const Key('removeCustomSub_custom_1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Spotify (RM 20.00/mo)'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
