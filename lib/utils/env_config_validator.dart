/// Validation result for application runtime environment configuration (AIO-211).
class EnvValidationReport {
  final List<String> errors;
  final List<String> warnings;

  const EnvValidationReport({
    required this.errors,
    required this.warnings,
  });

  bool get isValid => errors.isEmpty;
}

/// Validates Flutter client & serverless environment configuration keys while
/// flagging leaked server-only secrets or placeholder strings (AIO-211).
class EnvConfigValidator {
  static final RegExp _placeholderRegex = RegExp(
    r'^(?:your[-_]|replace[-_]|changeme|example|xxx|<.*>)',
    caseSensitive: false,
  );
  static final RegExp _googleKeyRegex = RegExp(r'^AIza[0-9A-Za-z\-_]{16,}$');

  /// Returns whether [value] looks like an unconfigured template placeholder.
  static bool isPlaceholder(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty || _placeholderRegex.hasMatch(trimmed);
  }

  /// Masks secret characters cleanly for startup diagnostics.
  static String maskValue(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return '<unset>';
    if (trimmed.length <= 6) return '***';
    return '${trimmed.substring(0, 3)}***${trimmed.substring(trimmed.length - 3)}';
  }

  /// Validates client-safe Dart environment pairs (`SUPABASE_URL`,
  /// `SUPABASE_ANON_KEY`, optional `APP_URL`). Rejects privileged server secrets
  /// (`SUPABASE_SERVICE_ROLE_KEY`, `GEMINI_API_KEY`) if exposed in client env.
  static EnvValidationReport validateClientEnv(Map<String, String> env) {
    final errors = <String>[];
    final warnings = <String>[];

    final supabaseUrl = (env['SUPABASE_URL'] ?? '').trim();
    if (isPlaceholder(supabaseUrl)) {
      errors.add('SUPABASE_URL is missing or uses a template placeholder.');
    } else {
      final parsed = Uri.tryParse(supabaseUrl);
      if (parsed == null || parsed.scheme != 'https' || !parsed.hasAuthority) {
        errors.add('SUPABASE_URL must be a valid HTTPS URL.');
      }
    }

    final anonKey = (env['SUPABASE_ANON_KEY'] ?? '').trim();
    if (isPlaceholder(anonKey) || anonKey.length < 20) {
      errors.add('SUPABASE_ANON_KEY is missing or malformed.');
    } else if (anonKey.toLowerCase().contains('service_role')) {
      errors.add('SUPABASE_ANON_KEY must never contain a service_role key.');
    }

    if ((env['SUPABASE_SERVICE_ROLE_KEY'] ?? '').trim().isNotEmpty) {
      errors.add('SUPABASE_SERVICE_ROLE_KEY must not be bundled in client env.');
    }
    if ((env['GEMINI_API_KEY'] ?? '').trim().isNotEmpty ||
        _googleKeyRegex.hasMatch((env['GOOGLE_API_KEY'] ?? '').trim())) {
      errors.add('Gemini API keys must stay server-side and out of client bundles.');
    }

    final appUrl = (env['APP_URL'] ?? '').trim();
    if (appUrl.isNotEmpty) {
      final parsed = Uri.tryParse(appUrl);
      if (parsed == null ||
          !parsed.hasAuthority ||
          (parsed.scheme != 'https' && parsed.scheme != 'http')) {
        warnings.add('APP_URL should be a valid HTTP/HTTPS origin.');
      }
    }

    return EnvValidationReport(errors: errors, warnings: warnings);
  }

  /// Generates a redacted key/value diagnostic map without exposing raw secrets.
  static Map<String, String> safeSummary(Map<String, String> env) {
    final summary = <String, String>{};
    env.forEach((key, value) {
      final upper = key.toUpperCase();
      final isSensitive = upper.contains('KEY') ||
          upper.contains('SECRET') ||
          upper.contains('TOKEN') ||
          upper.contains('PASSWORD');
      summary[key] = isSensitive ? maskValue(value) : value.trim();
    });
    return summary;
  }
}
