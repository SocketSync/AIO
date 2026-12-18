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
      final submitBtn = find.text('Continue to Dashboard');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();
      expect(find.text('Please fill out all registration fields.'), findsOneWidget);

      // 2. Short password (< 6 characters) triggers length validation
      await tester.enterText(find.widgetWithText(TextField, 'Full name'), 'Alice Tan');
      await tester.enterText(
        find.widgetWithText(TextField, 'Google / Gmail address'),
        'alice.aio203@gmail.com',
      );
      await tester.enterText(find.widgetWithText(TextField, 'Create password'), 'Ab1!');
      await tester.pump();
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();
      expect(
        find.text('Password must be at least 6 characters long.'),
        findsOneWidget,
      );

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
}
