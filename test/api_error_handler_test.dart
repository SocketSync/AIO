import 'dart:async';
import 'dart:io';

import 'package:finwise_app/utils/api_error_handler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-208: ApiErrorHandler', () {
    test('extracts backend JSON message for 400 and 413 responses', () {
      final bad = ApiErrorHandler.fromResponse(
        statusCode: 400,
        body: '{"success":false,"message":"Invalid currency code"}',
      );
      expect(bad.code, ApiErrorCode.badRequest);
      expect(bad.userMessage, 'Invalid currency code');
      expect(bad.retryable, isFalse);

      final large = ApiErrorHandler.fromResponse(
        statusCode: 413,
        body: '{"error":"Image exceeds 10MB limit"}',
      );
      expect(large.code, ApiErrorCode.payloadTooLarge);
      expect(large.userMessage, 'Image exceeds 10MB limit');
    });

    test('marks 429 and 5xx errors as retryable and parses Retry-After header', () {
      final limited = ApiErrorHandler.fromResponse(
        statusCode: 429,
        headers: {'Retry-After': '12'},
      );
      expect(limited.code, ApiErrorCode.rateLimited);
      expect(limited.retryable, isTrue);
      expect(limited.retryAfterSeconds, 12);

      final unavailable = ApiErrorHandler.fromResponse(statusCode: 503);
      expect(unavailable.code, ApiErrorCode.serverError);
      expect(unavailable.retryable, isTrue);
    });

    test('normalizes auth errors cleanly without exposing raw stack text', () {
      final unauth = ApiErrorHandler.fromResponse(statusCode: 401);
      final forbidden = ApiErrorHandler.fromResponse(statusCode: 403);
      final method = ApiErrorHandler.fromResponse(statusCode: 405);

      expect(unauth.code, ApiErrorCode.unauthorized);
      expect(forbidden.code, ApiErrorCode.forbidden);
      expect(method.code, ApiErrorCode.methodNotAllowed);
      expect(unauth.toJson()['success'], isFalse);
    });

    test('maps TimeoutException, SocketException, and FormatException accurately', () {
      final timeout = ApiErrorHandler.fromException(TimeoutException('timed out'));
      expect(timeout.code, ApiErrorCode.timeout);
      expect(timeout.retryable, isTrue);

      final socket = ApiErrorHandler.fromException(const SocketException('offline'));
      expect(socket.code, ApiErrorCode.networkUnavailable);
      expect(socket.retryable, isTrue);

      final format = ApiErrorHandler.fromException(const FormatException('bad json'));
      expect(format.code, ApiErrorCode.invalidResponse);
      expect(format.retryable, isFalse);
    });
  });
}
