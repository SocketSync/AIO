import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:finwise_app/main.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/add_transaction_screen.dart';
import 'package:finwise_app/screens/budgets_screen.dart';
import 'package:finwise_app/screens/dashboard_screen.dart';
import 'package:finwise_app/screens/insights_screen.dart';
import 'package:finwise_app/screens/login_screen.dart';
import 'package:finwise_app/screens/main_navigation_shell.dart';
import 'package:finwise_app/screens/profile_screen.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:finwise_app/screens/simulator_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/services/database_service.dart';
import 'package:finwise_app/widgets/add_edit_transaction_dialog.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AuthService().signOut();
  });

  tearDown(() async {
    await AuthService().signOut();
  });
  testWidgets(
      '1. Login screen smoke test - strictly renders FinWise branding & Google Sign-In only',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    expect(find.text('FinWise'), findsWidgets);
    expect(find.text('AI-Powered Personal Financial Intelligence'),
        findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);

    // Verify zero school or UTM ID options exist
    expect(find.textContaining('UTM'), findsNothing);
    expect(find.textContaining('Matric'), findsNothing);
  });

  testWidgets('Google account picker renders without a ListTile paint error',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/register');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Up with Google (Gmail)'));
    await tester.pumpAndSettle();

    expect(find.text('Google Accounts'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Goals route loads without notifying providers during build',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();
    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );
    await tester.pumpAndSettle();

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/goals');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  test('Goal creation explains when Supabase is not configured', () async {
    final provider = SavingsGoalProvider();

    final error = await provider.addGoal(
      goalName: 'Emergency fund',
      targetAmount: 1000,
      targetDate: DateTime.now().add(const Duration(days: 30)),
    );

    expect(error, 'Savings goals require a configured Supabase backend.');
  });

  testWidgets(
      '2. Dashboard screen smoke test - renders balance, quick services, recent transactions & FAB',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    // Navigate to dashboard
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/dashboard');
    await tester.pumpAndSettle();

    // Verify Dashboard Core Components
    expect(find.text('Total Net Balance'), findsOneWidget);
    expect(find.text('Recent Transactions'), findsOneWidget);

    // Verify Quick Action Modules Grid
    expect(find.text('Budgeting'), findsWidgets);
    expect(find.text('Savings Goals'), findsWidgets);
    expect(find.text('AI Insights'), findsWidgets);
    expect(find.text('Forecast'), findsWidgets);
    expect(find.text('Simulator'), findsWidgets);

    // Verify Floating Action Button
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Add Transaction'), findsWidgets);
  });

  testWidgets('Savings Goals route opens the goals screen and create dialog',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/goals');
    await tester.pumpAndSettle();

    expect(find.text('No savings goals yet'), findsOneWidget);
    expect(find.text('+ Add New Goal'), findsOneWidget);

    await tester.tap(find.text('+ Add New Goal'));
    await tester.pumpAndSettle();

    expect(find.text('New Savings Goal'), findsOneWidget);
    expect(find.text('Goal Name'), findsAtLeastNWidgets(1));
    expect(find.text('Target Amount (RM)'), findsAtLeastNWidgets(1));
  });

  testWidgets(
      '3. Add Transaction screen smoke test - renders inputs and form controls',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    // Navigate to add transaction
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/add-transaction');
    await tester.pumpAndSettle();

    expect(find.text('Add Transaction'), findsOneWidget);
    expect(find.text('Amount'), findsOneWidget);
    expect(find.text('RM'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Note'), findsAtLeastNWidgets(1));
    expect(find.text('Description'), findsAtLeastNWidgets(1));
    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Save Transaction'), findsOneWidget);
  });

  test('4. Database Service CRUD test - Create, Read, Update, Delete',
      () async {
    final db = DatabaseService();
    const testUserId = 'test_user_sprint1';

    // 1. Initial Read
    final initialList = await db.getTransactions(testUserId);
    expect(initialList.isNotEmpty, true);
    final initialCount = initialList.length;

    // 2. Create (Write to database)
    final newTx = TransactionRecord(
      id: 'mock_tx_001',
      userId: testUserId,
      title: 'Mock Test Expense',
      amount: 45.00,
      type: TransactionType.expense,
      categoryId: 'food_dining',
      date: DateTime.now(),
      notes: 'Test transaction entry for Sprint 1 verification',
    );
    final created = await db.createTransaction(newTx);
    expect(created.id, 'mock_tx_001');

    // 3. Read Verification
    final updatedList = await db.getTransactions(testUserId);
    expect(updatedList.length, initialCount + 1);
    expect(updatedList.any((t) => t.title == 'Mock Test Expense'), true);

    // 4. Update
    final modifiedTx = created.copyWith(
      title: 'Updated Mock Test Expense',
      amount: 55.00,
    );
    final updated = await db.updateTransaction(modifiedTx);
    expect(updated.title, 'Updated Mock Test Expense');
    expect(updated.amount, 55.00);

    // 5. Delete
    final deleteResult = await db.deleteTransaction('mock_tx_001', testUserId);
    expect(deleteResult, true);
    final finalList = await db.getTransactions(testUserId);
    expect(finalList.length, initialCount);
    expect(finalList.any((t) => t.id == 'mock_tx_001'), false);
  });

  testWidgets(
      '5. Register screen smoke test - Google Sign-Up and zero school/matric references',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/register');
    await tester.pumpAndSettle();

    expect(find.text('Register'), findsWidgets);
    expect(find.text('Sign Up with Google (Gmail)'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Google / Gmail Address'), findsOneWidget);
    expect(find.text('Create Password'), findsOneWidget);

    // Verify zero school or UTM ID options exist
    expect(find.textContaining('UTM'), findsNothing);
    expect(find.textContaining('Matric'), findsNothing);
  });

  testWidgets(
      '6. Forgot Password screen test - renders email input, send button, and zero school references',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/forgot-password');
    await tester.pumpAndSettle();

    expect(find.text('Reset Password'), findsWidgets);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsOneWidget);
    expect(find.text('Back to Sign In'), findsOneWidget);

    // Verify zero school or UTM ID options exist
    expect(find.textContaining('UTM'), findsNothing);
    expect(find.textContaining('Matric'), findsNothing);
  });

  testWidgets(
      '6b. Forgot Password resend cooldown timer counts down 60s, resends without Form crash, and disposes cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/forgot-password');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'test.user@gmail.com');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();

    expect(find.text('Check your email'), findsOneWidget);
    expect(find.text('Resend in 60s'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Resend in 59s'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );

    await tester.pump(const Duration(seconds: 59));
    expect(find.text('Resend Email'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNotNull,
    );

    await tester.tap(find.text('Resend Email'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Resend in 60s'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );

    navigator.pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  test(
      '7. Password Verification with Database - Rejects incorrect password and accepts matching password',
      () async {
    final auth = AuthService();

    // Test 1: Incorrect password fails with exception
    expect(
      () => auth.signInWithPassword(
          email: 'demo@finwise-app.xyz', password: 'WrongPassword123!'),
      throwsA(isA<Exception>()),
    );

    // Test 2: Unregistered email fails with exception
    expect(
      () => auth.signInWithPassword(
          email: 'unregistered.user@gmail.com', password: 'AnyPassword!'),
      throwsA(isA<Exception>()),
    );

    // Test 3: Matching password succeeds
    final user = await auth.signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );
    expect(user, isNotNull);
    expect(user!.email, 'demo@finwise-app.xyz');
  });

  test(
      '8. User Database Separation - Isolated transaction partitions for separate user accounts',
      () async {
    final db = DatabaseService();
    const userA = '00000000-0000-4000-8000-000000000001';
    const userB = '00000000-0000-4000-8000-000000000002';

    // 1. Fetch User A's transactions
    final listA = await db.getTransactions(userA);
    // 2. Fetch User B's transactions
    final listB = await db.getTransactions(userB);

    // Verify User A and User B have separate partitions
    expect(listA.isNotEmpty, true);
    expect(listB.isNotEmpty, true);
    expect(listA.first.userId, userA);
    expect(listB.first.userId, userB);

    // Add transaction to User A only
    final newTxA = TransactionRecord(
      id: 'tx_userA_exclusive',
      userId: userA,
      title: 'User A Exclusive Tech Gear',
      amount: 199.00,
      type: TransactionType.expense,
      categoryId: 'shopping',
      date: DateTime.now(),
    );
    await db.createTransaction(newTxA);

    // Verify User A has it, but User B does NOT have it
    final updatedA = await db.getTransactions(userA);
    final updatedB = await db.getTransactions(userB);
    expect(updatedA.any((t) => t.id == 'tx_userA_exclusive'), true);
    expect(updatedB.any((t) => t.id == 'tx_userA_exclusive'), false);
  });

  testWidgets(
      '9. AuthGate startup redirect - active session lands on MainNavigationShell instead of LoginScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    expect(find.byType(MainNavigationShell), findsOneWidget);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('Total Net Balance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '10. Route guards - unauthenticated protected routes redirect to LoginScreen and authenticated routes open',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    const protectedRoutes = [
      '/dashboard',
      '/budgets',
      '/goals',
      '/insights',
      '/simulator',
      '/profile',
      '/add-transaction',
      '/receipt-scanner',
      '/scanner',
    ];

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    for (final route in protectedRoutes) {
      navigator.pushNamed(route);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget,
          reason:
              'Unauthenticated route $route should redirect to LoginScreen');
      expect(find.byType(MainNavigationShell), findsNothing);
      expect(find.byType(DashboardScreen), findsNothing);
      expect(find.byType(BudgetsScreen), findsNothing);
      expect(find.byType(InsightsScreen), findsNothing);
      expect(find.byType(SimulatorScreen), findsNothing);
      expect(find.byType(ProfileScreen), findsNothing);
      expect(find.byType(AddTransactionScreen), findsNothing);
      expect(find.byType(ReceiptScannerScreen), findsNothing);
    }

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );
    await tester.pumpAndSettle();

    navigator.pushNamed('/receipt-scanner');
    await tester.pumpAndSettle();

    expect(find.byType(ReceiptScannerScreen), findsOneWidget);
    expect(find.text('Smart Receipt AI'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '11. signOut clears session state, resets provider caches, and clears navigation stack to LoginScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    final BuildContext appContext = tester.element(find.byType(MaterialApp));
    final txProvider =
        Provider.of<TransactionProvider>(appContext, listen: false);
    final goalProvider =
        Provider.of<SavingsGoalProvider>(appContext, listen: false);

    txProvider.setSearchQuery('Salary');
    expect(txProvider.transactions, isNotEmpty);
    expect(txProvider.currentUserId, isNotEmpty);
    expect(goalProvider.currentUserId, isNotEmpty);

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/profile');
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(navigator.canPop(), isTrue);

    await AuthService().signOut();
    await tester.pumpAndSettle();

    expect(AuthService().isAuthenticated, isFalse);
    expect(AuthService().currentUser, isNull);
    expect(txProvider.transactions, isEmpty);
    expect(txProvider.searchQuery, isEmpty);
    expect(txProvider.currentUserId, isEmpty);
    expect(goalProvider.goals, isEmpty);
    expect(goalProvider.currentUserId, isEmpty);
    expect(navigator.canPop(), isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(MainNavigationShell), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '12a. onAuthStateChange signedOut returns user to LoginScreen and clears stack & provider caches',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    final BuildContext appContext = tester.element(find.byType(MaterialApp));
    final txProvider =
        Provider.of<TransactionProvider>(appContext, listen: false);
    final goalProvider =
        Provider.of<SavingsGoalProvider>(appContext, listen: false);

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/add-transaction');
    await tester.pumpAndSettle();
    navigator.pushNamed('/profile');
    await tester.pumpAndSettle();
    expect(navigator.canPop(), isTrue);

    AuthService().handleAuthStateChange(AuthChangeEvent.signedOut, null);
    await tester.pumpAndSettle();

    expect(AuthService().isAuthenticated, isFalse);
    expect(AuthService().currentUser, isNull);
    expect(txProvider.transactions, isEmpty);
    expect(txProvider.currentUserId, isEmpty);
    expect(goalProvider.goals, isEmpty);
    expect(goalProvider.currentUserId, isEmpty);
    expect(navigator.canPop(), isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(AddTransactionScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '12b. onAuthStateChange tokenRefreshed with null session clears session and returns to LoginScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    final BuildContext appContext = tester.element(find.byType(MaterialApp));
    final txProvider =
        Provider.of<TransactionProvider>(appContext, listen: false);
    final goalProvider =
        Provider.of<SavingsGoalProvider>(appContext, listen: false);

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/profile');
    await tester.pumpAndSettle();
    expect(navigator.canPop(), isTrue);

    AuthService().handleAuthStateChange(AuthChangeEvent.tokenRefreshed, null);
    await tester.pumpAndSettle();

    expect(AuthService().isAuthenticated, isFalse);
    expect(AuthService().currentUser, isNull);
    expect(txProvider.transactions, isEmpty);
    expect(txProvider.currentUserId, isEmpty);
    expect(goalProvider.goals, isEmpty);
    expect(goalProvider.currentUserId, isEmpty);
    expect(navigator.canPop(), isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '13. Add Transaction form validation - shows inline errors for empty fields and non-positive amounts',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/add-transaction');
    await tester.pumpAndSettle();

    final saveButton = find.text('Save Transaction');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter amount'), findsOneWidget);
    expect(find.text('Please select an account'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter valid amount > 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '14. MainNavigationShell bottom nav routes Goals, Insights, Profile, Home and + correctly without swapping active tab',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    FontWeight? weightFor(Key key, String label) {
      final finder = find.descendant(
        of: find.byKey(key),
        matching: find.text(label),
      );
      return tester.widget<Text>(finder).style?.fontWeight;
    }

    int currentShellTab() =>
        tester
            .widgetList<IndexedStack>(
              find.descendant(
                of: find.byType(MainNavigationShell),
                matching: find.byType(IndexedStack),
              ),
            )
            .first
            .index ??
        -1;

    expect(currentShellTab(), 0);
    expect(weightFor(const Key('nav_home'), 'Home'), FontWeight.bold);
    expect(weightFor(const Key('nav_goals'), 'Goals'), FontWeight.normal);
    expect(weightFor(const Key('nav_insights'), 'Insights'), FontWeight.normal);

    // Tap Goals -> index 1, Goals active, Insights inactive
    await tester.tap(find.byKey(const Key('nav_goals')));
    await tester.pumpAndSettle();
    expect(currentShellTab(), 1);
    expect(weightFor(const Key('nav_goals'), 'Goals'), FontWeight.bold);
    expect(weightFor(const Key('nav_insights'), 'Insights'), FontWeight.normal);

    // Tap Insights -> index 2, Insights active, Goals inactive
    await tester.tap(find.byKey(const Key('nav_insights')));
    await tester.pumpAndSettle();
    expect(currentShellTab(), 2);
    expect(weightFor(const Key('nav_insights'), 'Insights'), FontWeight.bold);
    expect(weightFor(const Key('nav_goals'), 'Goals'), FontWeight.normal);
    expect(find.text('AI Financial Assistant'), findsOneWidget);

    // Tap Profile -> index 4, Profile active
    await tester.tap(find.byKey(const Key('nav_profile')));
    await tester.pumpAndSettle();
    expect(currentShellTab(), 4);
    expect(weightFor(const Key('nav_profile'), 'Profile'), FontWeight.bold);

    // Tap Home -> back to index 0
    await tester.tap(find.byKey(const Key('nav_home')));
    await tester.pumpAndSettle();
    expect(currentShellTab(), 0);
    expect(weightFor(const Key('nav_home'), 'Home'), FontWeight.bold);

    // Tap center '+' button -> opens AddTransactionScreen
    await tester.tap(find.byKey(const Key('nav_add')));
    await tester.pumpAndSettle();
    expect(find.byType(AddTransactionScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '15. FinWiseScrollBehavior enables touch, mouse, and trackpad drag scrolling on MaterialApp',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    final MaterialApp app =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.scrollBehavior, isA<FinWiseScrollBehavior>());
    final Set<PointerDeviceKind> devices = app.scrollBehavior!.dragDevices;
    expect(devices.contains(PointerDeviceKind.touch), isTrue);
    expect(devices.contains(PointerDeviceKind.mouse), isTrue);
    expect(devices.contains(PointerDeviceKind.trackpad), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '16. Redesigned InsightsScreen renders all sections cleanly without overflow on mobile and desktop viewports',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp(initialRoute: '/insights'));
    await tester.pumpAndSettle();

    expect(find.text('SMART ADVISORY'), findsOneWidget);
    expect(find.text('AI Financial Assistant'), findsOneWidget);
    expect(find.text('Cash Flow Forecast'), findsOneWidget);
    expect(find.text('Predicted Surplus'), findsOneWidget);
    expect(find.text('High Confidence'), findsOneWidget);
    expect(find.text('Behavioral Diagnostic'), findsOneWidget);
    expect(find.text('Spending Behavior Habit'), findsOneWidget);
    expect(find.text('Recurring Expense Alert'), findsOneWidget);
    expect(find.text('Smart Optimization'), findsOneWidget);
    expect(find.text('Ask FinWise Assistant'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Resize to desktop viewport and verify interactive quick-prompt evaluation
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();

    final chipFinder = find.text('Can I afford dining out tonight?');
    await tester.ensureVisible(chipFinder);
    await tester.tap(chipFinder);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('FinWise Live Response'), findsOneWidget);
    expect(find.textContaining('surplus'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '17. AddTransactionScreen preserves field order and supports Cash, searchable Malaysian Bank, and E-Wallet Account selection',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AuthService().signInWithPassword(
      email: 'demo@finwise-app.xyz',
      password: 'FinWise2026!',
    );

    await tester.pumpWidget(const FinWiseApp());
    await tester.pumpAndSettle();

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed('/add-transaction');
    await tester.pumpAndSettle();

    // Verify top-to-bottom vertical field ordering:
    // Type -> Date -> Amount -> Category -> Account -> Note -> Description -> Save Transaction
    final double typeY = tester.getTopLeft(find.text('Expense')).dy;
    final double dateY = tester.getTopLeft(find.text('Date')).dy;
    final double amountY = tester.getTopLeft(find.text('Amount')).dy;
    final double categoryY = tester.getTopLeft(find.text('Category')).dy;
    final double accountY = tester.getTopLeft(find.text('Account')).dy;
    final double noteY = tester.getTopLeft(find.text('Note').first).dy;
    final double descriptionY = tester.getTopLeft(find.text('Description').first).dy;
    final double saveY = tester.getTopLeft(find.text('Save Transaction')).dy;

    expect(typeY < dateY, isTrue);
    expect(dateY < amountY, isTrue);
    expect(amountY < categoryY, isTrue);
    expect(categoryY < accountY, isTrue);
    expect(accountY < noteY, isTrue);
    expect(noteY < descriptionY, isTrue);
    expect(descriptionY < saveY, isTrue);

    // Open Account picker and verify Cash, Bank, and E-Wallet options
    final accountFinder = find.text('Select Account');
    await tester.ensureVisible(accountFinder);
    await tester.tap(accountFinder);
    await tester.pumpAndSettle();

    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Bank'), findsOneWidget);
    expect(find.text('E-Wallet'), findsOneWidget);

    // Select Bank -> searchable Malaysian banks list
    await tester.tap(find.text('Bank'));
    await tester.pumpAndSettle();
    expect(find.text('Select Malaysian Bank'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Maybank');
    await tester.pumpAndSettle();
    final maybankOption = find.descendant(
      of: find.byType(ListTile),
      matching: find.text('Maybank'),
    );
    expect(maybankOption, findsOneWidget);

    await tester.tap(maybankOption);
    await tester.pumpAndSettle();
    expect(find.text('Maybank'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('18. AIO-88: Google OAuth signInWithGoogle and signOut cache scrubbing',
      () async {
    final auth = AuthService();
    final db = DatabaseService();

    final googleUser = await auth.signInWithGoogle(
      selectedEmail: 'oauth.tester@gmail.com',
      selectedName: 'OAuth Tester',
    );
    expect(googleUser, isNotNull);
    expect(googleUser!.provider, 'google');
    expect(googleUser.email, 'oauth.tester@gmail.com');
    expect(auth.isAuthenticated, isTrue);

    await db.createTransaction(
      TransactionRecord(
        id: 'oauth_tx_1',
        userId: googleUser.id,
        title: 'OAuth Coffee',
        amount: 12.50,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        date: DateTime(2026, 12, 1),
      ),
    );
    final txsBeforeSignOut = await db.getTransactions(googleUser.id);
    expect(txsBeforeSignOut, isNotEmpty);

    await auth.signOut();
    expect(auth.currentUser, isNull);
    expect(auth.isAuthenticated, isFalse);
    expect(auth.lastOAuthLaunched, isFalse);
    final txsAfterSignOut = await db.getTransactions(googleUser.id);
    expect(txsAfterSignOut, isEmpty);
  });

  test('19. AIO-100: TransactionProvider month filters recalculate totals and handle Dec/Jan year rollover',
      () async {
    final provider = TransactionProvider();
    await provider.fetchTransactions('aio100_user');
    await provider.addTransaction(
      title: 'Dec Salary',
      amount: 3000,
      type: TransactionType.income,
      categoryId: 'salary',
      date: DateTime(2025, 12, 15),
    );
    await provider.addTransaction(
      title: 'Dec Rent',
      amount: 800,
      type: TransactionType.expense,
      categoryId: 'bills_utilities',
      date: DateTime(2025, 12, 20),
    );
    await provider.addTransaction(
      title: 'Jan Groceries',
      amount: 250,
      type: TransactionType.expense,
      categoryId: 'groceries',
      date: DateTime(2026, 1, 5),
    );

    // All Months default
    expect(provider.selectedMonth, isNull);
    expect(provider.filteredTransactions.length, 3);
    expect(provider.totalIncome, 3000.0);
    expect(provider.totalExpense, 1050.0);
    expect(provider.totalBalance, 1950.0);

    // December 2025
    provider.setMonthFilter(DateTime(2025, 12, 1));
    expect(provider.filteredTransactions.length, 2);
    expect(provider.totalIncome, 3000.0);
    expect(provider.totalExpense, 800.0);
    expect(provider.totalBalance, 2200.0);

    // Rollover to January 2026
    provider.nextMonth();
    expect(provider.selectedMonth, DateTime(2026, 1, 1));
    expect(provider.filteredTransactions.length, 1);
    expect(provider.totalIncome, 0.0);
    expect(provider.totalExpense, 250.0);
    expect(provider.totalBalance, -250.0);

    // Empty month (Feb 2026)
    provider.nextMonth();
    expect(provider.selectedMonth, DateTime(2026, 2, 1));
    expect(provider.filteredTransactions, isEmpty);
    expect(provider.totalIncome, 0.0);
    expect(provider.totalExpense, 0.0);
    expect(provider.totalBalance, 0.0);

    // Roll backward Jan -> Dec
    provider.previousMonth();
    provider.previousMonth();
    expect(provider.selectedMonth, DateTime(2025, 12, 1));

    // Clear resets to All Months
    provider.clearFilters();
    expect(provider.selectedMonth, isNull);
    expect(provider.filteredTransactions.length, 3);
  });

  testWidgets(
      '20. AIO-102: AddEditTransactionDialog pre-populates fields, preserves receiptItems prices, and rejects invalid amount',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final original = TransactionRecord(
      id: 'tx_edit_001',
      userId: 'aio102_user',
      title: 'AEON Mall',
      amount: 120.00,
      type: TransactionType.expense,
      categoryId: 'groceries',
      accountType: 'Bank',
      accountName: 'Maybank',
      date: DateTime(2026, 12, 1),
      receiptItems: const [
        {'item_name': 'Milk', 'quantity': 2, 'price': 12.50, 'category': 'Groceries'},
      ],
    );

    List<Map<String, dynamic>>? savedItems;
    double? savedAmount;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddEditTransactionDialog(
            transactionToEdit: original,
            onSave: ({
              required String title,
              required double amount,
              required TransactionType type,
              required String categoryId,
              String? accountType,
              String? accountName,
              required DateTime date,
              String? notes,
              List<Map<String, dynamic>> receiptItems = const [],
            }) {
              savedAmount = amount;
              savedItems = receiptItems;
              return true;
            },
          ),
        ),
      ),
    );

    expect(find.text('Edit Transaction'), findsOneWidget);
    expect(find.text('Maybank'), findsOneWidget);

    // Invalid amount check
    await tester.enterText(find.widgetWithText(TextFormField, '120.00'), '0');
    final submitBtn = find.text('Update Transaction');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pump();
    expect(find.text('Enter a valid amount greater than 0'), findsOneWidget);
    expect(savedAmount, isNull);

    // Valid edit preserves receiptItems price
    await tester.enterText(find.widgetWithText(TextFormField, '0'), '135.50');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(savedAmount, 135.50);
    expect(savedItems, isNotNull);
    expect(savedItems!.first['price'], 12.50);

    // copyWith clearNotes works cleanly
    final cleared = original.copyWith(clearNotes: true);
    expect(cleared.notes, isNull);
  });
}

// AIO-141: Automated widget and unit tests.
