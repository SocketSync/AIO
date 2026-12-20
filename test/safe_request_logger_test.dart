import 'package:finwise_app/utils/safe_request_logger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-210: SafeRequestLogger', () {
    test('redacts sensitive HTTP headers and preserves safe content headers', () {
      final sanitized = SafeRequestLogger.sanitizeHeaders({
        'Authorization': 'Bearer super.secret.token',
        'x-api-key': 'AIzaSyFakeKey1234567890123456',
        'apikey': 'sb_anon_key_value',
        'Cookie': 'session=abc123',
        'Content-Type': 'application/json',
      });

      expect(sanitized['Authorization'], SafeRequestLogger.redactedValue);
      expect(sanitized['x-api-key'], SafeRequestLogger.redactedValue);
      expect(sanitized['apikey'], SafeRequestLogger.redactedValue);
      expect(sanitized['Cookie'], SafeRequestLogger.redactedValue);
      expect(sanitized['Content-Type'], 'application/json');
    });

    test('redacts sensitive URI query parameters while keeping benign filters', () {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1/models?key=AIzaSecretValue1234567&month=2026-12',
      );
      final cleaned = SafeRequestLogger.sanitizeUri(uri);

      expect(cleaned, isNot(contains('AIzaSecretValue')));
      expect(cleaned, contains('key=%5BREDACTED%5D'));
      expect(cleaned, contains('month=2026-12'));
    });

    test('recursively redacts credentials and emails in nested payloads and raw JSON', () {
      final sanitizedMap = SafeRequestLogger.sanitizeBody({
        'email': 'edwin@example.com',
        'password': 'MyPassword123!',
        'nested': {
          'accessToken': 'tok_live_999',
          'merchant': 'ZUS Coffee',
          'amount': 14.50,
        },
        'notes': 'Contact alice@finwise.app with Bearer abcDEF12345',
      }) as Map<String, dynamic>;

      expect(sanitizedMap['email'], SafeRequestLogger.redactedValue);
      expect(sanitizedMap['password'], SafeRequestLogger.redactedValue);
      expect(sanitizedMap['nested']['accessToken'], SafeRequestLogger.redactedValue);
      expect(sanitizedMap['nested']['merchant'], 'ZUS Coffee');
      expect(sanitizedMap['nested']['amount'], 14.50);
      expect(sanitizedMap['notes'], isNot(contains('alice@finwise.app')));
      expect(sanitizedMap['notes'], isNot(contains('abcDEF12345')));

      final logEntry = SafeRequestLogger.buildLogEntry(
        method: 'post',
        uri: Uri.parse('https://finwise.app/api/scan-receipt?token=xyz123'),
        statusCode: 200,
        durationMs: 320,
        requestBody: '{"gemini_api_key":"AIzaFakeSecret1234567890","currency":"RM"}',
      );
      expect(logEntry['method'], 'POST');
      expect(logEntry['body']['gemini_api_key'], SafeRequestLogger.redactedValue);
      expect(logEntry['body']['currency'], 'RM');
    });
  });
}
