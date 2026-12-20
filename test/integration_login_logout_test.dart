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

  group('AIO-204: Login and Logout integration flow', () {
    testWidgets('user can enter demo session from login screen and sign out cleanly',
        (WidgetTester tester) async {
      final auth = AuthService();
      tester.view.physicalSize = const Size(1280, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final events = <AuthSessionEvent>[];
      final sub = auth.sessionEvents.listen(events.add);
      addTearDown(sub.cancel);

      await tester.pumpWidget(
        MaterialApp(
          home: const WebPortalLoginScreen(),
          routes: {
            '/dashboard': (context) => Scaffold(
                  body: Column(
                    children: [
                      const Text('FinWise Dashboard'),
                      ElevatedButton(
                        onPressed: () async {
                          await AuthService().signOut();
                          if (context.mounted) {
                            Navigator.of(context).pushReplacementNamed('/');
                          }
                        },
                        child: const Text('Log Out'),
                      ),
                    ],
                  ),
                ),
            '/register': (_) => const Scaffold(body: Text('Register')),
          },
        ),
      );

      // 1. Starts unauthenticated on Login screen
      expect(auth.currentUser, isNull);
      expect(find.text('Explore the demo'), findsOneWidget);

      // 2. Tap demo entry -> navigates to dashboard and populates session
      await tester.ensureVisible(find.text('Explore the demo'));
      await tester.tap(find.text('Explore the demo'));
      await tester.pumpAndSettle();

      expect(find.text('FinWise Dashboard'), findsOneWidget);
      expect(auth.currentUser, isNotNull);

      // 3. Tap Log Out -> clears session and returns to login screen
      await tester.tap(find.text('Log Out'));
      await tester.pumpAndSettle();

      expect(auth.currentUser, isNull);
      expect(find.text('Explore the demo'), findsOneWidget);
      expect(events, contains(AuthSessionEvent.signedOut));
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty credentials show inline validation and keep user signed out',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: WebPortalLoginScreen()),
      );

      await tester.tap(find.text('Log in with email'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your email address.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
      expect(AuthService().currentUser, isNull);
    });
  });
}
