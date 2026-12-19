import 'package:finwise_app/utils/rate_limit_handler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-209: RateLimitHandler', () {
    test('computes bounded exponential backoff and respects Retry-After headers', () {
      final handler = RateLimitHandler(
        config: const RateLimitConfig(
          maxRetries: 3,
          baseDelay: Duration(milliseconds: 500),
          maxDelay: Duration(seconds: 4),
        ),
      );

      expect(handler.computeBackoffDelay(0), const Duration(milliseconds: 500));
      expect(handler.computeBackoffDelay(1), const Duration(milliseconds: 1000));
      expect(handler.computeBackoffDelay(2), const Duration(milliseconds: 2000));
      expect(handler.computeBackoffDelay(3), const Duration(seconds: 4));
      expect(handler.computeBackoffDelay(5), const Duration(seconds: 4));

      // Respects larger Retry-After within maxDelay cap
      expect(
        handler.computeBackoffDelay(0, retryAfterHeader: '3'),
        const Duration(seconds: 3),
      );
      expect(
        handler.computeBackoffDelay(0, retryAfterHeader: '30'),
        const Duration(seconds: 4),
      );
    });

    test('retries 429 and 503 with exponential delays until succeeding', () async {
      final recordedDelays = <Duration>[];
      final handler = RateLimitHandler(
        config: const RateLimitConfig(
          maxRetries: 3,
          baseDelay: Duration(milliseconds: 200),
          maxDelay: Duration(seconds: 2),
        ),
        delay: (d) async => recordedDelays.add(d),
      );

      final statuses = [429, 503, 200];
      var calls = 0;

      final result = await handler.executeWithRetry<String>((attempt) async {
        final code = statuses[calls++];
        return RetryableHttpResult<String>(
          statusCode: code,
          data: code == 200 ? 'Insight OK' : null,
          retryAfterHeader: code == 429 ? '1' : null,
        );
      });

      expect(result.isSuccess, isTrue);
      expect(result.data, 'Insight OK');
      expect(calls, 3);
      expect(recordedDelays, [
        const Duration(seconds: 1),
        const Duration(milliseconds: 400),
      ]);
    });

    test('does not retry non-retryable 400 responses', () async {
      final recordedDelays = <Duration>[];
      final handler = RateLimitHandler(delay: (d) async => recordedDelays.add(d));
      var calls = 0;

      final result = await handler.executeWithRetry<String>((_) async {
        calls++;
        return const RetryableHttpResult<String>(statusCode: 400);
      });

      expect(result.statusCode, 400);
      expect(calls, 1);
      expect(recordedDelays, isEmpty);
    });

    test('throws RateLimitExceededException when maxRetries exhausted on 429', () async {
      final recordedDelays = <Duration>[];
      final handler = RateLimitHandler(
        config: const RateLimitConfig(
          maxRetries: 2,
          baseDelay: Duration(milliseconds: 100),
          maxDelay: Duration(seconds: 1),
        ),
        delay: (d) async => recordedDelays.add(d),
      );

      await expectLater(
        handler.executeWithRetry<String>(
          (_) async => const RetryableHttpResult<String>(
            statusCode: 429,
            retryAfterHeader: '5',
          ),
        ),
        throwsA(
          isA<RateLimitExceededException>()
              .having((e) => e.attempts, 'attempts', 3)
              .having((e) => e.lastStatusCode, 'lastStatusCode', 429),
        ),
      );
      expect(recordedDelays, hasLength(2));
    });
  });
}
