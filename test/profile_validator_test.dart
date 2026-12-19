import 'package:finwise_app/utils/profile_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-184: ProfileValidator', () {
    test('accepts complete valid profile and financial preference inputs', () {
      final errors = ProfileValidator.validateAll(
        displayName: 'Edwin Oo',
        email: 'edwin@finwise.app',
        username: 'edwin_05',
        phone: '+6012-3456789',
        currency: 'RM',
        monthlyBudget: '2500.00',
      );
      expect(errors, isEmpty);
    });

    test('validates display name length and angle brackets', () {
      expect(ProfileValidator.validateDisplayName(''), isNotNull);
      expect(ProfileValidator.validateDisplayName('A'), isNotNull);
      expect(ProfileValidator.validateDisplayName('<Admin>'), isNotNull);
      expect(ProfileValidator.validateDisplayName('A' * 61), isNotNull);
      expect(ProfileValidator.validateDisplayName('Alice Tan'), isNull);
    });

    test('validates email, username, and optional phone rules', () {
      expect(ProfileValidator.validateEmail('not-an-email'), isNotNull);
      expect(ProfileValidator.validateEmail('alice@example.com'), isNull);

      expect(ProfileValidator.validateUsername('ab'), isNotNull);
      expect(ProfileValidator.validateUsername('bad user!'), isNotNull);
      expect(ProfileValidator.validateUsername('finwise_user1'), isNull);

      expect(ProfileValidator.validatePhone(''), isNull);
      expect(ProfileValidator.validatePhone('123'), isNotNull);
      expect(ProfileValidator.validatePhone('+60 12 345 6789'), isNull);
    });

    test('validates supported currency codes and monthly budget bounds', () {
      expect(ProfileValidator.validateCurrency('JPY'), isNotNull);
      expect(ProfileValidator.validateCurrency('SGD'), isNull);

      expect(ProfileValidator.validateMonthlyBudget('0'), isNotNull);
      expect(ProfileValidator.validateMonthlyBudget('-100'), isNotNull);
      expect(ProfileValidator.validateMonthlyBudget('abc'), isNotNull);
      expect(ProfileValidator.validateMonthlyBudget('20000000'), isNotNull);
      expect(ProfileValidator.validateMonthlyBudget('3200.50'), isNull);
    });
  });
}
