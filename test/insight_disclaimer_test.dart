import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/insights_screen.dart';
import 'package:finwise_app/screens/simulator_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/theme/app_theme.dart';
import 'package:finwise_app/widgets/ai_purchase_insight_card.dart';
import 'package:finwise_app/widgets/insight_disclaimer_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AIO-177: AI insight disclaimer banner', () {
    testWidgets('InsightDisclaimerBanner renders cleanly in light and dark themes',
        (WidgetTester tester) async {
      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: InsightDisclaimerBanner(),
            ),
          ),
        );
        expect(find.byKey(const Key('insight_disclaimer_banner')), findsOneWidget);
        expect(
          find.text(InsightDisclaimerBanner.defaultMessage),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('AiPurchaseInsightCard, InsightsScreen, and SimulatorScreen display disclaimers',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final auth = AuthService();
      final txProvider = TransactionProvider();
      final goalProvider = SavingsGoalProvider();
      addTearDown(() {
        txProvider.dispose();
        goalProvider.dispose();
      });

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: txProvider,
          child: const MaterialApp(
            home: Scaffold(body: AiPurchaseInsightCard()),
          ),
        ),
      );
      expect(find.byKey(const Key('insight_disclaimer_banner')), findsOneWidget);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthService>.value(value: auth),
            ChangeNotifierProvider<TransactionProvider>.value(value: txProvider),
            ChangeNotifierProvider<SavingsGoalProvider>.value(value: goalProvider),
          ],
          child: const MaterialApp(home: InsightsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('insight_disclaimer_banner')),
        findsAtLeastNWidgets(1),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: txProvider,
          child: const MaterialApp(home: SimulatorScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('insight_disclaimer_banner')), findsOneWidget);
    });
  });
}
