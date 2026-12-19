import 'dart:convert';

/// Redacts sensitive credentials, tokens, API keys, cookies, and emails before
/// emitting structured HTTP request/response logs (AIO-210).
class SafeRequestLogger {
  static const String redactedValue = '[REDACTED]';

  static const Set<String> _sensitiveHeaderKeys = {
    'authorization',
    'proxy-authorization',
    'x-api-key',
    'api-key',
    'apikey',
    'x-goog-api-key',
    'x-supabase-auth',
    'cookie',
    'set-cookie',
  };

  static const Set<String> _sensitiveFieldKeys = {
    'password',
    'passwd',
    'secret',
    'token',
    'access_token',
    'accesstoken',
    'refresh_token',
    'refreshtoken',
    'id_token',
    'apikey',
    'api_key',
    'gemini_api_key',
    'service_role_key',
    'authorization',
    'cookie',
    'email',
    'phone',
  };

  static const Set<String> _sensitiveQueryKeys = {
    'key',
    'api_key',
    'apikey',
    'token',
    'access_token',
    'refresh_token',
    'code',
    'secret',
  };

  static final RegExp _bearerRegex = RegExp(
    r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
    caseSensitive: false,
  );
  static final RegExp _jwtRegex = RegExp(
    r'\beyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{6,}\b',
  );
  static final RegExp _googleKeyRegex = RegExp(r'\bAIza[0-9A-Za-z\-_]{16,}\b');
  static final RegExp _emailRegex = RegExp(
    r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b',
  );

  /// Redacts inline Bearer tokens, JWTs, Google API keys, and email addresses.
  static String sanitizeText(String raw) {
    return raw
        .replaceAll(_bearerRegex, 'Bearer $redactedValue')
        .replaceAll(_jwtRegex, redactedValue)
        .replaceAll(_googleKeyRegex, redactedValue)
        .replaceAll(_emailRegex, redactedValue);
  }

  /// Strips sensitive query parameter values from [uri] while preserving path.
  static String sanitizeUri(Uri uri) {
    if (uri.queryParameters.isEmpty) {
      return sanitizeText(uri.toString());
    }
    final sanitizedQuery = <String, dynamic>{};
    uri.queryParametersAll.forEach((key, values) {
      if (_sensitiveQueryKeys.contains(key.toLowerCase())) {
        sanitizedQuery[key] = redactedValue;
      } else {
        sanitizedQuery[key] =
            values.length == 1 ? sanitizeText(values.first) : values.map(sanitizeText).toList();
      }
    });
    return uri.replace(queryParameters: sanitizedQuery).toString();
  }

  /// Redacts sensitive HTTP header values case-insensitively.
  static Map<String, String> sanitizeHeaders(Map<String, String> headers) {
    final cleaned = <String, String>{};
    headers.forEach((key, value) {
      if (_sensitiveHeaderKeys.contains(key.toLowerCase())) {
        cleaned[key] = redactedValue;
      } else {
        cleaned[key] = sanitizeText(value);
      }
    });
    return cleaned;
  }

  /// Recursively redacts sensitive keys inside Maps, Lists, or raw JSON strings.
  static Object? sanitizeBody(Object? body) {
    if (body == null) return null;
    if (body is Map) {
      final result = <String, dynamic>{};
      body.forEach((rawKey, value) {
        final key = rawKey.toString();
        final normalized = key.toLowerCase().replaceAll('-', '_');
        if (_sensitiveFieldKeys.contains(normalized) ||
            normalized.contains('password') ||
            normalized.contains('secret') ||
            normalized.contains('token')) {
          result[key] = redactedValue;
        } else {
          result[key] = sanitizeBody(value);
        }
      });
      return result;
    }
    if (body is List) {
      return body.map(sanitizeBody).toList();
    }
    if (body is String) {
      final trimmed = body.trim();
      if ((trimmed.startsWith('{') && trimmed.endsWith('}')) ||
          (trimmed.startsWith('[') && trimmed.endsWith(']'))) {
        try {
          final decoded = jsonDecode(trimmed);
          return sanitizeBody(decoded);
        } catch (_) {
          return sanitizeText(body);
        }
      }
      return sanitizeText(body);
    }
    return body;
  }

  /// Formats a sanitized structured log payload suitable for diagnostics.
  static Map<String, dynamic> buildLogEntry({
    required String method,
    required Uri uri,
    int? statusCode,
    int? durationMs,
    Map<String, String>? headers,
    Object? requestBody,
  }) {
    return {
      'method': method.toUpperCase(),
      'url': sanitizeUri(uri),
      if (statusCode != null) 'statusCode': statusCode,
      if (durationMs != null) 'durationMs': durationMs,
      if (headers != null) 'headers': sanitizeHeaders(headers),
      if (requestBody != null) 'body': sanitizeBody(requestBody),
    };
  }
}
