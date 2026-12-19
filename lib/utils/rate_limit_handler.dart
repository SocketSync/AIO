import 'dart:async';

/// Retry policy configuration for Gemini and backend API requests (AIO-209).
class RateLimitConfig {
  final int maxRetries;
  final Duration baseDelay;
  final Duration maxDelay;

  const RateLimitConfig({
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 400),
    this.maxDelay = const Duration(seconds: 8),
  });
}

/// Raised when all retry attempts are exhausted after rate-limit or transient
/// upstream failures (`429`, `503`, `504`).
class RateLimitExceededException implements Exception {
  final int attempts;
  final int? lastStatusCode;
  final Duration? suggestedRetryAfter;

  const RateLimitExceededException({
    required this.attempts,
    this.lastStatusCode,
    this.suggestedRetryAfter,
  });

  @override
  String toString() =>
      'Gemini API rate limit exceeded after $attempts attempt(s). Please retry shortly.';
}

/// Result envelope inspected by [RateLimitHandler.executeWithRetry].
class RetryableHttpResult<T> {
  final int statusCode;
  final T? data;
  final String? retryAfterHeader;

  const RetryableHttpResult({
    required this.statusCode,
    this.data,
    this.retryAfterHeader,
  });

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

typedef DelayCallback = Future<void> Function(Duration duration);

/// Implements bounded exponential backoff and `Retry-After` header support for
/// Gemini Vision and AI Purchase Insights API calls (AIO-209).
class RateLimitHandler {
  final RateLimitConfig config;
  final DelayCallback _delay;

  RateLimitHandler({
    this.config = const RateLimitConfig(),
    DelayCallback? delay,
  }) : _delay = delay ?? Future<void>.delayed;

  static const Set<int> retryableStatusCodes = {429, 503, 504};

  /// Returns whether [statusCode] qualifies for retry (`429`, `503`, `504`).
  static bool isRetryableStatus(int statusCode) =>
      retryableStatusCodes.contains(statusCode);

  /// Parses integer seconds from an HTTP `Retry-After` header if present.
  static Duration? parseRetryAfter(String? headerValue) {
    final trimmed = (headerValue ?? '').trim();
    if (trimmed.isEmpty) return null;
    final seconds = int.tryParse(trimmed);
    if (seconds == null || seconds < 0) return null;
    return Duration(seconds: seconds);
  }

  /// Computes bounded exponential delay (`baseDelay * 2^attemptIndex`),
  /// honoring [retryAfterHeader] when larger, clamped by [RateLimitConfig.maxDelay].
  Duration computeBackoffDelay(int attemptIndex, {String? retryAfterHeader}) {
    final safeIndex = attemptIndex < 0 ? 0 : (attemptIndex > 10 ? 10 : attemptIndex);
    final multiplier = 1 << safeIndex;
    final rawMs = config.baseDelay.inMilliseconds * multiplier;
    final parsedRetryAfter = parseRetryAfter(retryAfterHeader);
    final candidateMs = parsedRetryAfter != null && parsedRetryAfter.inMilliseconds > rawMs
        ? parsedRetryAfter.inMilliseconds
        : rawMs;
    final boundedMs = candidateMs > config.maxDelay.inMilliseconds
        ? config.maxDelay.inMilliseconds
        : candidateMs;
    return Duration(milliseconds: boundedMs);
  }

  /// Executes [operation] up to `1 + config.maxRetries` times, retrying on
  /// retryable status codes (`429`, `503`, `504`).
  Future<RetryableHttpResult<T>> executeWithRetry<T>(
    Future<RetryableHttpResult<T>> Function(int attempt) operation,
  ) async {
    RetryableHttpResult<T>? lastResult;

    for (var attempt = 0; attempt <= config.maxRetries; attempt++) {
      final result = await operation(attempt);
      lastResult = result;
      if (result.isSuccess || !isRetryableStatus(result.statusCode)) {
        return result;
      }

      if (attempt == config.maxRetries) {
        break;
      }

      final waitDuration = computeBackoffDelay(
        attempt,
        retryAfterHeader: result.retryAfterHeader,
      );
      await _delay(waitDuration);
    }

    throw RateLimitExceededException(
      attempts: config.maxRetries + 1,
      lastStatusCode: lastResult?.statusCode,
      suggestedRetryAfter: parseRetryAfter(lastResult?.retryAfterHeader),
    );
  }
}
