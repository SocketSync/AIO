import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/services/database_service.dart';

void main() {
  test('AIO-138: demo identity is recognized without changing auth state', () {
    expect(
      AuthService.isDemoIdentity(
        userId: AuthService.demoUserId,
        email: 'ordinary@example.com',
      ),
      isTrue,
    );
    expect(
      AuthService.isDemoIdentity(
        userId: '00000000-0000-4000-8000-000000000002',
        email: ' DEMO@FINWISE-APP.XYZ ',
      ),
      isTrue,
    );
    expect(
      AuthService.isDemoIdentity(
        userId: '00000000-0000-4000-8000-000000000002',
        email: 'ordinary@example.com',
      ),
      isFalse,
    );
  });

  test('AIO-138: database service rejects demo profile mutations', () async {
    final database = DatabaseService();

    await expectLater(
      database.updateFullUserProfile(
        userId: AuthService.demoUserId,
        displayName: 'Mutated',
        email: AuthService.demoEmail,
      ),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      database.updateCurrencyPreference(AuthService.demoUserId, 'USD'),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      database.updateMonthlyBudget(AuthService.demoUserId, 5000),
      throwsA(isA<StateError>()),
    );
  });
}
