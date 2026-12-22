import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/providers/profile_provider.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/theme_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/add_transaction_screen.dart';
import 'package:finwise_app/screens/budgets_screen.dart';
import 'package:finwise_app/screens/dashboard_screen.dart';
import 'package:finwise_app/screens/insights_screen.dart';
import 'package:finwise_app/screens/login_screen.dart';
import 'package:finwise_app/screens/main_navigation_shell.dart';
import 'package:finwise_app/screens/profile_screen.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:finwise_app/screens/register_screen.dart';
import 'package:finwise_app/screens/simulator_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/widgets/goal_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _ViewportGoalProvider extends SavingsGoalProvider {
  final List<SavingsGoal> seeded;
  _ViewportGoalProvider(this.seeded);

  @override
  List<SavingsGoal> get goals => seeded;

  @override
  List<SavingsGoal> get activeGoals =>
      seeded.where((g) => !g.isCompleted).toList();

  @override
  Future<void> fetchGoals(String userId) async {}
}

void main() {
  const mobileViewports = <Size>[
    Size(320, 568), // iPhone SE (narrowest)
    Size(360, 740), // Compact Android
    Size(390, 844), // Standard iPhone
    Size(430, 932), // Large Phone
  ];

  Future<void> pumpAndAssertNoOverflow(
    WidgetTester tester,
    Widget child, {
    required Size size,
    double textScale = 1.0,
    required AuthService auth,
    required TransactionProvider txProvider,
    required SavingsGoalProvider goalProvider,
    required ProfileProvider profileProvider,
    required ThemeProvider themeProvider,
  }) async {
    final errors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      errors.add(details);
    };
    addTearDown(() {
      FlutterError.onError = previousOnError;
    });

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: auth),
          ChangeNotifierProvider<TransactionProvider>.value(value: txProvider),
          ChangeNotifierProvider<SavingsGoalProvider>.value(value: goalProvider),
          ChangeNotifierProvider<ProfileProvider>.value(value: profileProvider),
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ],
        child: MaterialApp(
          builder: (context, widget) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: widget!,
          ),
          home: child,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    FlutterError.onError = previousOnError;
    expect(
      errors.map((e) => e.exceptionAsString()).toList(),
      isEmpty,
      reason: 'Unexpected FlutterError/overflow at ${size.width}x${size.height} (scale $textScale) on ${child.runtimeType}',
    );
  }

  group('AIO-217: Mobile viewport layout & overflow regression', () {
    testWidgets('all core screens lay out cleanly across 320px-430px and 1.25x text scale',
        (WidgetTester tester) async {
      final auth = AuthService();
      final txProvider = TransactionProvider();
      final now = DateTime.now();
      final goalProvider = _ViewportGoalProvider([
        SavingsGoal(
          id: 'mv-1',
          userId: 'u1',
          goalName: 'Emergency Reserve',
          targetAmount: 3000,
          currentSavedAmount: 1200,
          targetDate: now.add(const Duration(days: 45)),
          createdAt: now,
          updatedAt: now,
        ),
        SavingsGoal(
          id: 'mv-2',
          userId: 'u1',
          goalName: 'Completed Goal',
          targetAmount: 500,
          currentSavedAmount: 500,
          targetDate: now.add(const Duration(days: 5)),
          createdAt: now,
          updatedAt: now,
        ),
        SavingsGoal(
          id: 'mv-3',
          userId: 'u1',
          goalName: 'Overdue Goal',
          targetAmount: 800,
          currentSavedAmount: 200,
          targetDate: now.subtract(const Duration(days: 3)),
          createdAt: now.subtract(const Duration(days: 30)),
          updatedAt: now,
        ),
      ]);
      final profileProvider = ProfileProvider();
      final themeProvider = ThemeProvider();
      addTearDown(() {
        txProvider.dispose();
        goalProvider.dispose();
        profileProvider.dispose();
        themeProvider.dispose();
        tester.view.resetPhysicalSize();
      });

      final screens = <Widget>[
        const LoginScreen(),
        const RegisterScreen(),
        const MainNavigationShell(initialTab: 0),
        const DashboardScreen(),
        const BudgetsScreen(initialTab: 0),
        const BudgetsScreen(initialTab: 1),
        const InsightsScreen(),
        const SimulatorScreen(),
        const AddTransactionScreen(),
        const ReceiptScannerScreen(initialState: ReceiptScanState.idle),
        const ReceiptScannerScreen(initialState: ReceiptScanState.preview),
        const ReceiptScannerScreen(initialState: ReceiptScanState.error),
        const ProfileScreen(),
      ];

      // Test every screen at narrowest (320x568) and standard (390x844) + 1.25x text scale
      for (final screen in screens) {
        await pumpAndAssertNoOverflow(
          tester,
          screen,
          size: mobileViewports[0],
          auth: auth,
          txProvider: txProvider,
          goalProvider: goalProvider,
          profileProvider: profileProvider,
          themeProvider: themeProvider,
        );
        await pumpAndAssertNoOverflow(
          tester,
          screen,
          size: mobileViewports[2],
          textScale: 1.25,
          auth: auth,
          txProvider: txProvider,
          goalProvider: goalProvider,
          profileProvider: profileProvider,
          themeProvider: themeProvider,
        );
      }

      // Also spot-check 360x740 and 430x932 on GoalCard states & MainNavigationShell
      for (final size in [mobileViewports[1], mobileViewports[3]]) {
        await pumpAndAssertNoOverflow(
          tester,
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: goalProvider.goals
                    .map((g) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GoalCard(goal: g),
                        ))
                    .toList(),
              ),
            ),
          ),
          size: size,
          auth: auth,
          txProvider: txProvider,
          goalProvider: goalProvider,
          profileProvider: profileProvider,
          themeProvider: themeProvider,
        );
      }
    });
  });
}
