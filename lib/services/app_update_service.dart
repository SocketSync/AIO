import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_http_client.dart';
import 'supabase_service.dart';

/// Single beta/release changelog entry displayed inside Notifications & Profile
/// across both Web and Mobile App.
class AppUpdateEntry {
  final String id;
  final String version;
  final int buildNumber;
  final String date;
  final String title;
  final String summary;
  final List<String> highlights;

  const AppUpdateEntry({
    required this.id,
    required this.version,
    required this.buildNumber,
    required this.date,
    required this.title,
    required this.summary,
    this.highlights = const [],
  });

  factory AppUpdateEntry.fromJson(Map<String, dynamic> json) {
    final rawHighlights = json['highlights'];
    final highlights = rawHighlights is List
        ? rawHighlights
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];
    return AppUpdateEntry(
      id: (json['id'] ?? 'release_unknown').toString().trim(),
      version: (json['version'] ?? AppUpdateService.currentVersion)
          .toString()
          .trim(),
      buildNumber: (json['buildNumber'] as num?)?.toInt() ?? 0,
      date: (json['date'] ?? '').toString().trim(),
      title: (json['title'] ?? 'FinWise Update').toString().trim(),
      summary: (json['summary'] ?? '').toString().trim(),
      highlights: highlights,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'version': version,
        'buildNumber': buildNumber,
        'date': date,
        'title': title,
        'summary': summary,
        'highlights': highlights,
      };
}

/// Complete update feed returned by `/api/version` (with bundled offline fallback).
class AppUpdateFeed {
  final String latestVersion;
  final int latestBuildNumber;
  final String channel;
  final String ipaDownloadPage;
  final List<AppUpdateEntry> updates;

  const AppUpdateFeed({
    required this.latestVersion,
    required this.latestBuildNumber,
    required this.channel,
    required this.ipaDownloadPage,
    required this.updates,
  });

  bool get hasNewerUpdate =>
      latestBuildNumber > AppUpdateService.currentBuildNumber;

  AppUpdateEntry? get latestEntry => updates.isNotEmpty ? updates.first : null;

  factory AppUpdateFeed.fromJson(Map<String, dynamic> json) {
    final rawUpdates = json['updates'];
    final updates = <AppUpdateEntry>[];
    if (rawUpdates is List) {
      for (final item in rawUpdates) {
        if (item is Map) {
          updates.add(
            AppUpdateEntry.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }
    return AppUpdateFeed(
      latestVersion:
          (json['appVersion'] ?? AppUpdateService.currentVersion).toString(),
      latestBuildNumber: (json['buildNumber'] as num?)?.toInt() ??
          (updates.isNotEmpty
              ? updates.first.buildNumber
              : AppUpdateService.currentBuildNumber),
      channel: (json['channel'] ?? AppUpdateService.currentChannel).toString(),
      ipaDownloadPage: (json['ipaDownloadPage'] ??
              AppUpdateService.defaultDownloadPage)
          .toString(),
      updates: updates.isNotEmpty ? updates : AppUpdateService.defaultFeed.updates,
    );
  }

  Map<String, dynamic> toJson() => {
        'appVersion': latestVersion,
        'buildNumber': latestBuildNumber,
        'channel': channel,
        'ipaDownloadPage': ipaDownloadPage,
        'updates': updates.map((e) => e.toJson()).toList(),
      };
}

/// Fetches and caches FinWise Beta release notes & update status from `/api/version`
/// so both Web and Mobile App users read identical update notes in Notifications.
class AppUpdateService {
  static const String currentVersion = 'Beta 1.0.2';
  static const int currentBuildNumber = 3;
  static const String currentChannel = 'beta';
  static const String defaultDownloadPage =
      'https://github.com/SocketSync/AIO/actions/workflows/build-mobile-packages.yml';
  static const String _cachePrefsKey = 'finwise_app_update_feed_v1';

  static const AppUpdateFeed defaultFeed = AppUpdateFeed(
    latestVersion: currentVersion,
    latestBuildNumber: currentBuildNumber,
    channel: currentChannel,
    ipaDownloadPage: defaultDownloadPage,
    updates: [
      AppUpdateEntry(
        id: 'release_beta_1_0_2',
        version: 'Beta 1.0.2',
        buildNumber: 3,
        date: '2026-12-31',
        title: 'FinWise Beta 1.0.2 Security Update',
        summary:
            'API rate limiting, authenticated AI requests, hardened cron & CORS/CSP security, and safer Android backup settings.',
        highlights: [
          'Added tiered server-side rate limiting across AI Chat, Receipt Scanner, Monthly Summary & Investing APIs',
          'Flutter App & Web now attach authenticated session headers when calling AI & Investing endpoints',
          'Hardened /api/scan-receipt (removed client API key override) and /api/investing-eod cron (fail-closed)',
          'Tightened CORS origin allowlist, added Content-Security-Policy (CSP), and disabled Android auto-backup',
        ],
      ),
      AppUpdateEntry(
        id: 'release_beta_1_0_1',
        version: 'Beta 1.0.1',
        buildNumber: 2,
        date: '2026-12-31',
        title: 'FinWise Beta 1.0.1 Update',
        summary:
            'Interactive Wallets & Assets breakdown by bank/e-wallet, per-wallet transaction recording, Wise & MY e-wallets, and separate Investing balance.',
        highlights: [
          'Tap Total Available Balance on Home to open Wallets & Assets breakdown',
          'Accurate per-bank & e-wallet balances (Maybank, RHB Bank, Wise, TnG, MAE, ShopeePay, GrabPay, BigPay & Cash)',
          'Tap any bank/wallet to view its transactions and record directly into that account (auto-synced with Home)',
          'Investing Balance displayed separately under Assets (excluded from Total Available Balance) with Combined Net Worth view',
        ],
      ),
      AppUpdateEntry(
        id: 'release_beta_1_0_0',
        version: 'Beta 1.0.0',
        buildNumber: 1,
        date: '2026-12-31',
        title: 'FinWise Beta 1.0.0 Update',
        summary:
            'Editable monthly budget, live iPhone camera receipt scanner, Ask FinWise AI Chat & realtime Web/App sync.',
        highlights: [
          'Editable Monthly Budget on Budget & Profile pages — synced across AI Chat, AI Summary & Alerts',
          'Real iPhone camera & gallery receipt scanner powered by Gemini Vision',
          'Live Ask FinWise AI Chat & AI Monthly Summary with optimized token usage',
          'Unified Web & Mobile features: Trip Groups, Split Bill & Investing 7PM EOD Tracker',
          'Real-time cloud sync between Web and Mobile apps',
        ],
      ),
    ],
  );

  static AppUpdateFeed? _cachedFeed;

  @visibleForTesting
  static void clearMemoryCache() {
    _cachedFeed = null;
  }

  static Future<AppUpdateFeed> loadCachedFeed() async {
    if (_cachedFeed != null) return _cachedFeed!;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cachePrefsKey);
      if (raw != null && raw.trim().isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final parsed = AppUpdateFeed.fromJson(
            Map<String, dynamic>.from(decoded),
          );
          if (parsed.updates.isNotEmpty) {
            _cachedFeed = parsed;
            return parsed;
          }
        }
      }
    } catch (_) {}
    return defaultFeed;
  }

  static Future<AppUpdateFeed> fetchUpdates({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedFeed != null) return _cachedFeed!;
    final client = createApiHttpClient();
    try {
      final uri = Uri.parse('${SupabaseService.apiBaseUrl}/api/version');
      final response = await client.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['updates'] is List) {
          final feed = AppUpdateFeed.fromJson(
            Map<String, dynamic>.from(decoded),
          );
          if (feed.updates.isNotEmpty) {
            _cachedFeed = feed;
            try {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString(_cachePrefsKey, jsonEncode(feed.toJson()));
            } catch (_) {}
            return feed;
          }
        }
      }
    } catch (_) {
      // Offline or blocked HTTP in tests — fall back cleanly to cache/default.
    } finally {
      client.close();
    }
    return loadCachedFeed();
  }
}
