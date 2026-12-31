import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/api_http_client.dart';

/// Singleton wrapper managing Supabase client initialization, runtime Web config
/// bootstrap (`/api/config`), and unified backend API base URL resolution.
///
/// Reads compile-time `--dart-define` values (`SUPABASE_URL`, `SUPABASE_ANON_KEY`,
/// `FINWISE_API_BASE_URL`) first, and on Flutter Web automatically falls back to
/// same-origin `/api/config` so deployed builds connect without hardcoded secrets.
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  static const _configuredUrl = String.fromEnvironment('SUPABASE_URL');
  static const _configuredAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const _configuredApiBaseUrl = String.fromEnvironment('FINWISE_API_BASE_URL');

  static String? _runtimeUrl;
  static String? _runtimeAnonKey;

  bool _isInitialized = false;

  /// Resolves the backend API base URL for `/api/*` serverless endpoints.
  /// Always normalizes bare `finwise-app.xyz` to `www.finwise-app.xyz` because
  /// bare domain returns HTTP 308 redirects that Dart POST clients do not follow.
  static String get apiBaseUrl {
    final override = _configuredApiBaseUrl.trim();
    if (override.isNotEmpty) {
      final clean = override.endsWith('/') ? override.substring(0, override.length - 1) : override;
      if (clean == 'https://finwise-app.xyz' || clean == 'http://finwise-app.xyz') {
        return 'https://www.finwise-app.xyz';
      }
      return clean;
    }
    if (kIsWeb) {
      final scheme = Uri.base.scheme.toLowerCase();
      if (scheme == 'http' || scheme == 'https') {
        final origin = Uri.base.origin;
        if (origin == 'https://finwise-app.xyz' || origin == 'http://finwise-app.xyz') {
          return 'https://www.finwise-app.xyz';
        }
        return origin;
      }
    }
    return 'https://www.finwise-app.xyz';
  }

  /// Active Supabase project URL (`--dart-define` or runtime `/api/config`).
  static String? get supabaseUrl {
    if (_configuredUrl.isNotEmpty) return _configuredUrl;
    if (_runtimeUrl != null && _runtimeUrl!.isNotEmpty) return _runtimeUrl;
    return null;
  }

  /// Active Supabase public anon key (`--dart-define` or runtime `/api/config`).
  static String? get supabaseAnonKey {
    if (_configuredAnonKey.isNotEmpty) return _configuredAnonKey;
    if (_runtimeAnonKey != null && _runtimeAnonKey!.isNotEmpty) return _runtimeAnonKey;
    return null;
  }

  /// Builds JSON request headers and attaches the active Supabase Bearer JWT
  /// when available so backend APIs can apply authenticated rate-limit tiers.
  static Map<String, String> authHeaders({Map<String, String>? extra}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      ...?extra,
    };
    try {
      final token = SupabaseService().client?.auth.currentSession?.accessToken;
      if (token != null && token.trim().isNotEmpty) {
        headers['Authorization'] = 'Bearer ${token.trim()}';
      }
    } catch (_) {}
    return headers;
  }

  /// Returns `true` when both `SUPABASE_URL` and `SUPABASE_ANON_KEY` are available
  /// and do not contain template placeholders.
  static bool get isConfigured {
    final url = supabaseUrl;
    final key = supabaseAnonKey;
    return url != null &&
        url.isNotEmpty &&
        !url.contains('your-project') &&
        key != null &&
        key.isNotEmpty &&
        !key.contains('your-supabase');
  }

  /// Attempts to load public Supabase credentials from `/api/config` on Web builds
  /// when compile-time `--dart-define` values were omitted.
  Future<void> _bootstrapRuntimeConfigFromWeb() async {
    if (!kIsWeb || isConfigured) return;
    final client = createApiHttpClient();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/config');
      final response = await client.get(uri).timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) return;
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final url = (decoded['supabaseUrl'] ?? '').toString().trim();
        final key = (decoded['supabaseAnonKey'] ?? '').toString().trim();
        if (url.isNotEmpty &&
            !url.contains('your-project') &&
            key.isNotEmpty &&
            !key.contains('your-supabase')) {
          _runtimeUrl = url;
          _runtimeAnonKey = key;
          debugPrint('[SupabaseService] Bootstrapped config from $uri');
        }
      }
    } catch (e) {
      debugPrint('[SupabaseService] Runtime /api/config bootstrap skipped: $e');
    } finally {
      client.close();
    }
  }

  /// Whether [initialize] has successfully initialized [Supabase.instance].
  bool get isInitialized => _isInitialized;

  /// Returns the active [SupabaseClient] once initialized, or `null` when
  /// credentials are unconfigured or initialization was deferred.
  SupabaseClient? get client {
    if (_isInitialized) {
      try {
        return Supabase.instance.client;
      } catch (e) {
        debugPrint('Supabase client error: $e');
        return null;
      }
    }
    return null;
  }

  /// Initializes Supabase via `--dart-define` credentials or Web `/api/config`.
  /// Safely no-ops if unconfigured or offline.
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    await _bootstrapRuntimeConfigFromWeb();

    if (!isConfigured) {
      debugPrint('[SupabaseService] Configuration not found or using placeholders.');
      return false;
    }

    try {
      await Supabase.initialize(
        url: supabaseUrl!,
        // ignore: deprecated_member_use
        anonKey: supabaseAnonKey!,
      );
      _isInitialized = true;
      debugPrint('[SupabaseService] Successfully connected to Supabase: $supabaseUrl');
      return true;
    } catch (e) {
      debugPrint('[SupabaseService] Initialization failed: $e');
      _isInitialized = false;
      return false;
    }
  }

  /// Tests Supabase connectivity by querying up to five category records.
  Future<Map<String, dynamic>> testConnection() async {
    if (!isConfigured) {
      await _bootstrapRuntimeConfigFromWeb();
    }
    if (!isConfigured) {
      return {
        'connected': false,
        'message': 'Supabase URL or Anon Key is missing.',
        'url': supabaseUrl ?? 'Not set',
      };
    }

    try {
      final supaClient = client;
      if (supaClient == null) {
        await initialize();
      }

      final activeClient = client;
      if (activeClient == null) {
        return {
          'connected': false,
          'message': 'Failed to instantiate Supabase client.',
          'url': supabaseUrl,
        };
      }

      final response = await activeClient
          .from('categories')
          .select('id, name')
          .limit(5);

      return {
        'connected': true,
        'message': 'Connected to Supabase PostgreSQL database successfully!',
        'url': supabaseUrl,
        'categories_count': (response as List).length,
      };
    } catch (e) {
      return {
        'connected': false,
        'message': 'Error querying Supabase: $e',
        'url': supabaseUrl,
      };
    }
  }
}
