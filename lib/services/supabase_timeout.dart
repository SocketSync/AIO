import 'dart:async';

/// Exception thrown when a Supabase query exceeds the configured timeout window.
class SupabaseTimeoutException implements Exception {
  final String operation;
  final Duration timeout;

  const SupabaseTimeoutException({
    required this.operation,
    required this.timeout,
  });

  String get userMessage =>
      '$operation timed out after ${timeout.inSeconds}s. Please check your connection and retry.';

  @override
  String toString() => 'SupabaseTimeoutException($operation, ${timeout.inSeconds}s)';
}

/// Centralized timeout wrapper for Supabase cloud queries (AIO-135).
class SupabaseQueryHelper {
  static const Duration defaultTimeout = Duration(seconds: 9);

  /// Executes [query] and enforces [timeout], throwing [SupabaseTimeoutException]
  /// when the backend request stalls instead of hanging indefinitely.
  static Future<T> runWithTimeout<T>(
    Future<T> Function() query, {
    Duration timeout = defaultTimeout,
    String operation = 'Cloud request',
  }) async {
    try {
      return await query().timeout(timeout);
    } on TimeoutException {
      throw SupabaseTimeoutException(operation: operation, timeout: timeout);
    }
  }
}
