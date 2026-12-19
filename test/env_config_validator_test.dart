import 'package:finwise_app/utils/env_config_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-211: EnvConfigValidator', () {
    test('accepts valid HTTPS client Supabase config and masks sensitive keys', () {
      final env = {
        'SUPABASE_URL': 'https://demo-project.supabase.co',
        'SUPABASE_ANON_KEY': 'sb_publishable_demo_token_0123456789abcdef',
        'APP_URL': 'https://finwise.example.com',
      };

      final report = EnvConfigValidator.validateClientEnv(env);
      expect(report.isValid, isTrue);
      expect(report.errors, isEmpty);
      expect(report.warnings, isEmpty);

      final summary = EnvConfigValidator.safeSummary(env);
      expect(summary['SUPABASE_URL'], 'https://demo-project.supabase.co');
      expect(summary['SUPABASE_ANON_KEY'], 'sb_***def');
      expect(summary['SUPABASE_ANON_KEY'], isNot(contains('0123456789')));
    });

    test('rejects placeholders, non-HTTPS Supabase URLs, and server-only keys in client env', () {
      final report = EnvConfigValidator.validateClientEnv({
        'SUPABASE_URL': 'http://your-project.supabase.co',
        'SUPABASE_ANON_KEY': 'replace_me',
        'SUPABASE_SERVICE_ROLE_KEY': 'secret_role_value_should_never_be_here',
        'GEMINI_API_KEY': 'AIzaSyFakeServerOnlyKey1234567',
        'APP_URL': 'ftp://bad-origin',
      });

      expect(report.isValid, isFalse);
      expect(report.errors.length, greaterThanOrEqualTo(4));
      expect(report.warnings, hasLength(1));
    });
  });
}
