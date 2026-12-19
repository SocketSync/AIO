import 'package:finwise_app/screens/register_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-203: RegisterScreen form validation & password strength', () {
    testWidgets('shows validation snackbars for empty fields, unchecked terms, and short passwords',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.runAsync(() async => AuthService().signOut());

      await tester.pumpWidget(
        MaterialApp(
          home: const RegisterScreen(),
          routes: {
            '/dashboard': (_) => const Scaffold(body: Text('Dashboard Target')),
          },
        ),
      );
      await tester.pumpAndSettle();

      // 1. Empty submission triggers missing-fields snackbar
      final messenger = ScaffoldMessenger.of(
        tester.element(find.byType(RegisterScreen)),
      );
      final submitBtn = find.text('Continue to Dashboard');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();
      expect(find.text('Please fill out all registration fields.'), findsOneWidget);
      messenger.clearSnackBars();
      await tester.pumpAndSettle();

      // 2. Short password (< 6 characters) triggers length validation
      await tester.enterText(find.byType(TextField).at(0), 'Alice Tan');
      await tester.enterText(find.byType(TextField).at(1), 'alice.aio203@gmail.com');
      await tester.enterText(find.byType(TextField).at(2), 'Ab1!');
      await tester.pump();
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();
      expect(
        find.text('Password must be at least 6 characters long.'),
        findsOneWidget,
      );
      messenger.clearSnackBars();
      await tester.pumpAndSettle();

      // 3. Unchecking Terms blocks submission with explicit snackbar
      final termsCheckbox = find.byType(Checkbox);
      await tester.ensureVisible(termsCheckbox);
      await tester.tap(termsCheckbox);
      await tester.pump();
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();
      expect(
        find.text('Please accept the Terms of Service to continue.'),
        findsOneWidget,
      );
    });
  });

  group('AIO-203: end-to-end registration submission and dashboard redirect', () {
    testWidgets('completes valid sign-up, updates AuthService, and navigates to /dashboard',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final auth = AuthService();
      await tester.runAsync(() async => auth.signOut());

      await tester.pumpWidget(
        MaterialApp(
          home: const RegisterScreen(),
          routes: {
            '/dashboard': (_) => const Scaffold(body: Text('FinWise Dashboard')),
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Full name'), 'Edwin Lim');
      await tester.enterText(
        find.widgetWithText(TextField, 'Google / Gmail address'),
        'edwin.aio203@gmail.com',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Create password'),
        'FinWise#2026',
      );
      await tester.pump();

      expect(find.text('8+ Characters'), findsOneWidget);
      expect(find.text('Contains Number'), findsOneWidget);
      expect(find.text('Special Symbol'), findsOneWidget);

      final submitBtn = find.text('Continue to Dashboard');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(auth.isAuthenticated, isTrue);
      expect(auth.currentUser?.email, 'edwin.aio203@gmail.com');
      expect(auth.currentUser?.displayName, 'Edwin Lim');
      expect(find.text('FinWise Dashboard'), findsOneWidget);

      await tester.runAsync(() async => auth.signOut());
    });
  });
}
