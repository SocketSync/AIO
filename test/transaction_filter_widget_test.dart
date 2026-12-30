import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/dashboard_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('AIO-201: transaction filters', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final txProvider = TransactionProvider();
    final auth = AuthService();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TransactionProvider>.value(value: txProvider),
          ChangeNotifierProvider<AuthService>.value(value: auth),
          ChangeNotifierProvider<SavingsGoalProvider>(create: (_) => SavingsGoalProvider()),
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('All Categories'), findsOneWidget);
  });
}
