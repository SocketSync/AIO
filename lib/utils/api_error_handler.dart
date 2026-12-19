import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Normalized API error classifications mapped across Vercel endpoints and
/// Flutter HTTP clients (AIO-208).
enum ApiErrorCode {
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  methodNotAllowed,
  payloadTooLarge,
  rateLimited,
  serverError,
  timeout,
  networkUnavailable,
  invalidResponse,
  unknown,
}

/// Consistent client-side representation of API errors parsed from HTTP status
/// codes, structured JSON envelopes, or runtime network exceptions (AIO-208).
class ApiErrorResponse {
  final int? statusCode;
  final ApiErrorCode code;
  final String userMessage;
  final bool retryable;
  final int? retryAfterSeconds;

  const ApiErrorResponse({
    this.statusCode,
    required this.code,
    required this.userMessage,
    this.retryable = false,
    this.retryAfterSeconds,
  });

  Map<String, dynamic> toJson() => {
        'success': false,
        'statusCode': statusCode,
        'code': code.name,
        'message': userMessage,
        'retryable': retryable,
        if (retryAfterSeconds != null) 'retryAfterSeconds': retryAfterSeconds,
      };
}

/// Parses backend JSON error envelopes and Dart transport exceptions into
/// consistent, safe user-facing [ApiErrorResponse] objects (AIO-208).
class ApiErrorHandler {
  static String? _extractEnvelopeMessage(String? rawBody) {
    final trimmed = (rawBody ?? '').trim();
    if (trimmed.isEmpty) return null;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map<String, dynamic>) {
        final msg = decoded['message'] ?? decoded['error'];
        if (msg is String && msg.trim().isNotEmpty) {
          return msg.trim();
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Maps an HTTP status code, optional response body, and headers into a
  /// normalized [ApiErrorResponse].
  static ApiErrorResponse fromResponse({
    required int statusCode,
    String? body,
    Map<String, String>? headers,
  }) {
    final serverMessage = _extractEnvelopeMessage(body);
    final retryHeader = headers?['retry-after'] ?? headers?['Retry-After'];
    final retryAfter = retryHeader != null ? int.tryParse(retryHeader.trim()) : null;

    switch (statusCode) {
      case 400:
        return ApiErrorResponse(
          statusCode: statusCode,
          code: ApiErrorCode.badRequest,
          userMessage: serverMessage ?? 'Invalid request payload. Please verify your inputs.',
        );
      case 401:
        return const ApiErrorResponse(
          statusCode: 401,
          code: ApiErrorCode.unauthorized,
          userMessage: 'Your session has expired. Please sign in again.',
        );
      case 403:
        return const ApiErrorResponse(
          statusCode: 403,
          code: ApiErrorCode.forbidden,
          userMessage: 'You do not have permission to perform this action.',
        );
      case 404:
        return const ApiErrorResponse(
          statusCode: 404,
          code: ApiErrorCode.notFound,
          userMessage: 'Requested service endpoint or record was not found.',
        );
      case 405:
        return const ApiErrorResponse(
          statusCode: 405,
          code: ApiErrorCode.methodNotAllowed,
          userMessage: 'HTTP method not allowed for this endpoint.',
        );
      case 413:
        return ApiErrorResponse(
          statusCode: statusCode,
          code: ApiErrorCode.payloadTooLarge,
          userMessage: serverMessage ?? 'Uploaded file is too large. Please resize and retry.',
        );
      case 429:
        return ApiErrorResponse(
          statusCode: 429,
          code: ApiErrorCode.rateLimited,
          userMessage: serverMessage ?? 'Too many requests right now. Please wait and retry.',
          retryable: true,
          retryAfterSeconds: retryAfter,
        );
      default:
        if (statusCode >= 500 && statusCode < 600) {
          return ApiErrorResponse(
            statusCode: statusCode,
            code: ApiErrorCode.serverError,
            userMessage: 'Service is temporarily unavailable. Please try again shortly.',
            retryable: true,
          );
        }
        return ApiErrorResponse(
          statusCode: statusCode,
          code: ApiErrorCode.unknown,
          userMessage: serverMessage ?? 'Unexpected API response ($statusCode).',
        );
    }
  }

  /// Maps runtime exceptions ([TimeoutException], [SocketException],
  /// [FormatException]) into user-safe [ApiErrorResponse] objects.
  static ApiErrorResponse fromException(Object error) {
    if (error is TimeoutException) {
      return const ApiErrorResponse(
        code: ApiErrorCode.timeout,
        userMessage: 'Request timed out. Please check your connection and retry.',
        retryable: true,
      );
    }
    if (error is SocketException) {
      return const ApiErrorResponse(
        code: ApiErrorCode.networkUnavailable,
        userMessage: 'Unable to reach FinWise servers. Check your internet connection.',
        retryable: true,
      );
    }
    if (error is FormatException) {
      return const ApiErrorResponse(
        code: ApiErrorCode.invalidResponse,
        userMessage: 'Received an invalid response format from the server.',
      );
    }
    return const ApiErrorResponse(
      code: ApiErrorCode.unknown,
      userMessage: 'An unexpected error occurred. Please try again.',
    );
  }
}
