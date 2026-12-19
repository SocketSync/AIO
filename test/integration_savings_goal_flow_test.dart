import 'package:finwise_app/models/savings_goal.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/screens/budgets_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/widgets/goal_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Isolated in-memory SavingsGoalProvider for integration tests.
/// Mirrors SavingsGoalService validation & SavingsGoalProvider state updates
/// without making any live Supabase network calls.
class _InMemorySavingsGoalProvider extends SavingsGoalProvider {
  _InMemorySavingsGoalProvider({
    List<SavingsGoal>? initialGoals,
    bool isLoadingOverride = false,
    String? errorOverride,
  })  : _items = List<SavingsGoal>.from(initialGoals ?? const []),
        _isLoadingOverride = isLoadingOverride,
        _errorOverride = errorOverride;

  final List<SavingsGoal> _items;
  bool _isLoadingOverride;
  String? _errorOverride;
  String _userId = '';
  int _nextId = 1;
  final List<String> fetchedUserIds = [];

  @override
  List<SavingsGoal> get goals => List<SavingsGoal>.unmodifiable(_items);

  @override
  bool get isLoading => _isLoadingOverride;

  @override
  String? get errorMessage => _errorOverride;

  @override
  String get currentUserId => _userId;

  @override
  List<SavingsGoal> get completedGoals =>
      _items.where((g) => g.isCompleted).toList();

  @override
  List<SavingsGoal> get overdueGoals =>
      _items.where((g) => g.isOverdue).toList();

  @override
  List<SavingsGoal> get activeGoals =>
      _items.where((g) => !g.isCompleted).toList();

  @override
  int get totalGoals => _items.length;

  @override
  Future<void> fetchGoals(String userId) async {
    _userId = userId;
    fetchedUserIds.add(userId);
    _items.sort((a, b) => a.targetDate.compareTo(b.targetDate));
    notifyListeners();
  }

  @override
  Future<String?> addGoal({
    required String goalName,
    required double targetAmount,
    required DateTime targetDate,
    double currentSavedAmount = 0.0,
  }) async {
    final trimmed = goalName.trim();
    if (trimmed.isEmpty) return 'Goal name cannot be empty.';
    if (trimmed.length > 150) {
      return 'Goal name must be 150 characters or fewer.';
    }
    if (targetAmount <= 0 || targetAmount.isNaN || targetAmount.isInfinite) {
      return 'Target amount must be a positive number.';
    }
    if (currentSavedAmount < 0 ||
        currentSavedAmount.isNaN ||
        currentSavedAmount.isInfinite) {
      return 'Saved amount cannot be negative.';
    }
    final now = DateTime.now();
    final todayDateOnly = DateTime(now.year, now.month, now.day);
    if (!targetDate.isAfter(todayDateOnly)) {
      return 'Target date must be a future date.';
    }

    _items.add(
      SavingsGoal(
        id: 'mock-goal-${_nextId++}',
        userId: _userId.isEmpty ? 'test-user' : _userId,
        goalName: trimmed,
        targetAmount: targetAmount,
        currentSavedAmount: currentSavedAmount,
        targetDate: targetDate,
        createdAt: now,
        updatedAt: now,
      ),
    );
    _items.sort((a, b) => a.targetDate.compareTo(b.targetDate));
    notifyListeners();
    return null;
  }

  @override
  Future<String?> updateGoal({
    required String goalId,
    required String goalName,
    required double targetAmount,
    required DateTime targetDate,
  }) async {
    final trimmed = goalName.trim();
    if (trimmed.isEmpty) return 'Goal name cannot be empty.';
    if (trimmed.length > 150) {
      return 'Goal name must be 150 characters or fewer.';
    }
    if (targetAmount <= 0 || targetAmount.isNaN || targetAmount.isInfinite) {
      return 'Target amount must be a positive number.';
    }

    final idx = _items.indexWhere((g) => g.id == goalId);
    if (idx == -1) return 'Goal not found.';

    _items[idx] = _items[idx].copyWith(
      goalName: trimmed,
      targetAmount: targetAmount,
      targetDate: targetDate,
      updatedAt: DateTime.now(),
    );
    _items.sort((a, b) => a.targetDate.compareTo(b.targetDate));
    notifyListeners();
    return null;
  }

  @override
  Future<String?> depositToGoal({
    required String goalId,
    required double depositAmount,
  }) async {
    if (depositAmount <= 0 ||
        depositAmount.isNaN ||
        depositAmount.isInfinite) {
      return 'Deposit amount must be a positive number.';
    }
    final idx = _items.indexWhere((g) => g.id == goalId);
    if (idx == -1) return 'Goal not found.';

    final existing = _items[idx];
    _items[idx] = existing.copyWith(
      currentSavedAmount: existing.currentSavedAmount + depositAmount,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return null;
  }

  @override
  Future<String?> deleteGoal(String goalId) async {
    _items.removeWhere((g) => g.id == goalId);
    notifyListeners();
    return null;
  }

  @override
  void clearError() {
    _errorOverride = null;
    notifyListeners();
  }

  @override
  void clear() {
    _items.clear();
    _isLoadingOverride = false;
    _errorOverride = null;
    _userId = '';
    notifyListeners();
  }
}

Widget _buildHarness({
  required SavingsGoalProvider goalProvider,
  int initialTab = 0,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthService>.value(value: AuthService()),
      ChangeNotifierProvider<SavingsGoalProvider>.value(value: goalProvider),
    ],
    child: MaterialApp(
      home: BudgetsScreen(initialTab: initialTab),
    ),
  );
}

void main() {
  group('AIO-206: Savings Goal Flow Integration Tests', () {
    testWidgets(
      'end-to-end CRUD, validation, deposit, completion, and delete flow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final provider = _InMemorySavingsGoalProvider();
        addTearDown(provider.dispose);

        await tester.pumpWidget(_buildHarness(goalProvider: provider));
        await tester.pumpAndSettle();

        // Starts on Monthly Budget tab; switch to Savings Goals tab.
        expect(find.text('Monthly Spending'), findsOneWidget);
        await tester.tap(find.text('Savings Goals'));
        await tester.pumpAndSettle();

        // Empty state rendered initially.
        expect(find.text('0 Active'), findsOneWidget);
        expect(find.text('No savings goals yet'), findsOneWidget);
        expect(find.text('Tap "+ Add New Goal" to get started.'), findsOneWidget);

        // Open Add Goal dialog and verify validation error on empty input.
        await tester.ensureVisible(find.text('+ Add New Goal'));
        await tester.tap(find.text('+ Add New Goal'));
        await tester.pumpAndSettle();

        expect(find.text('New Savings Goal'), findsOneWidget);
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(find.text('Goal name cannot be empty.'), findsOneWidget);

        // Enter invalid target amount -> verify error stays in dialog.
        final dialogFields = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        );
        await tester.enterText(dialogFields.at(0), 'Emergency Fund');
        await tester.enterText(dialogFields.at(1), '-50');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(
          find.text('Target amount must be a positive number.'),
          findsOneWidget,
        );

        // Enter valid goal details and save.
        await tester.enterText(dialogFields.at(1), '1000.00');
        await tester.enterText(dialogFields.at(2), '0.00');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        // Verify GoalCard appears with accurate progress.
        expect(find.byType(GoalCard), findsOneWidget);
        expect(find.text('Emergency Fund'), findsOneWidget);
        expect(find.text('1 Active'), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);
        expect(find.text('RM 0.00'), findsOneWidget);
        expect(find.text('RM 1,000.00'), findsNWidgets(2));

        // Open context menu -> Add Deposit -> check invalid then valid deposit.
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add Deposit'));
        await tester.pumpAndSettle();

        expect(find.text('Goal: Emergency Fund'), findsOneWidget);
        final depositField = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        );
        await tester.enterText(depositField, '0');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
        await tester.pumpAndSettle();

        expect(
          find.text('Deposit amount must be a positive number.'),
          findsOneWidget,
        );

        await tester.enterText(depositField, '300.00');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
        await tester.pumpAndSettle();

        expect(find.text('30%'), findsOneWidget);
        expect(find.text('RM 300.00'), findsOneWidget);
        expect(find.text('RM 700.00'), findsOneWidget);

        // Edit the goal name and target amount.
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();

        expect(find.text('Edit Goal'), findsOneWidget);
        final editFields = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        );
        expect(editFields, findsNWidgets(2)); // No initial saved field on edit
        await tester.enterText(editFields.at(0), 'Emergency Reserve');
        await tester.enterText(editFields.at(1), '800.00');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(find.text('Emergency Reserve'), findsOneWidget);
        expect(find.text('RM 800.00'), findsOneWidget);
        expect(find.text('RM 300.00'), findsOneWidget);
        expect(find.text('RM 500.00'), findsOneWidget);
        expect(find.text('38%'), findsOneWidget);

        // Deposit remaining + extra to reach completed & overfunded state.
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add Deposit'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          ),
          '600.00',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
        await tester.pumpAndSettle();

        expect(find.text('0 Active'), findsOneWidget);
        expect(find.text('✓ Completed'), findsOneWidget);
        expect(find.text('Goal achieved! 🎉'), findsOneWidget);
        expect(find.text('OVERFUNDED'), findsOneWidget);
        expect(find.text('+RM 100.00'), findsOneWidget);

        // Completed goal hides "Add Deposit" from menu; proceed to Delete.
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        expect(find.text('Add Deposit'), findsNothing);
        expect(find.text('Edit'), findsOneWidget);
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        expect(find.text('Delete Goal'), findsOneWidget);
        expect(
          find.text(
            'Are you sure you want to delete "Emergency Reserve"? This cannot be undone.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
        await tester.pumpAndSettle();

        expect(find.byType(GoalCard), findsNothing);
        expect(find.text('No savings goals yet'), findsOneWidget);
      },
    );

    testWidgets(
      'triggers fetchGoals for authenticated user and renders overdue + active goals',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final user = await AuthService().signInDemo();
        final now = DateTime.now();

        final provider = _InMemorySavingsGoalProvider(
          initialGoals: [
            SavingsGoal(
              id: 'g-overdue',
              userId: user.id,
              goalName: 'Past Due Laptop',
              targetAmount: 3000.0,
              currentSavedAmount: 1000.0,
              targetDate: now.subtract(const Duration(days: 4)),
              createdAt: now.subtract(const Duration(days: 30)),
              updatedAt: now,
            ),
            SavingsGoal(
              id: 'g-active',
              userId: user.id,
              goalName: 'Travel Fund',
              targetAmount: 2000.0,
              currentSavedAmount: 500.0,
              targetDate: now.add(const Duration(days: 20)),
              createdAt: now,
              updatedAt: now,
            ),
          ],
        );
        addTearDown(provider.dispose);

        await tester.pumpWidget(
          _buildHarness(goalProvider: provider, initialTab: 1),
        );
        await tester.pumpAndSettle();

        expect(provider.fetchedUserIds, contains(user.id));
        expect(find.text('2 Active'), findsOneWidget);
        expect(find.text('Past Due Laptop'), findsOneWidget);
        expect(find.text('⚠ Overdue'), findsOneWidget);
        expect(
          find.text('Past target date – consider updating your goal.'),
          findsOneWidget,
        );
        expect(find.text('Travel Fund'), findsOneWidget);
        expect(find.text('25%'), findsOneWidget);
      },
    );

    testWidgets(
      'displays loading indicator and error banner states cleanly',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final loadingProvider =
            _InMemorySavingsGoalProvider(isLoadingOverride: true);
        addTearDown(loadingProvider.dispose);

        await tester.pumpWidget(
          _buildHarness(goalProvider: loadingProvider, initialTab: 1),
        );
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        final errorProvider = _InMemorySavingsGoalProvider(
          errorOverride: 'Failed to load savings goals. Please try again.',
        );
        addTearDown(errorProvider.dispose);

        await tester.pumpWidget(
          _buildHarness(goalProvider: errorProvider, initialTab: 1),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Failed to load savings goals. Please try again.'),
          findsOneWidget,
        );
      },
    );
  });
}
