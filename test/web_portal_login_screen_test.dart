import 'package:finwise_app/screens/web_portal_login_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() async {
    await AuthService().signOut();
  });

  tearDown(() async {
    await AuthService().signOut();
  });

  testWidgets('validates email form and lays out on narrow and wide screens',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: const WebPortalLoginScreen(),
        routes: {
          '/dashboard': (_) => const Scaffold(body: Text('Dashboard')),
          '/register': (_) => const Scaffold(body: Text('Register')),
        },
      ),
    );

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Log in with email'), findsOneWidget);
    expect(find.text('Explore the demo'), findsOneWidget);

    await tester.tap(find.text('Log in with email'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpAndSettle();
    expect(find.text('Make every\nmoney decision\ncount.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo entry opens the dashboard without credentials',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const WebPortalLoginScreen(),
        routes: {
          '/dashboard': (_) => const Scaffold(body: Text('Dashboard')),
          '/register': (_) => const Scaffold(body: Text('Register')),
        },
      ),
    );

    await tester.tap(find.text('Explore the demo'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
