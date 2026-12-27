import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_insight_history_entry.dart';

class AiInsightHistoryService {
  static const int maxEntriesPerUser = 20;
  static const String _keyPrefix = 'finwise_ai_insight_history_';

  final Map<String, List<AiInsightHistoryEntry>> _memoryFallback = {};

  static String storageKeyForUser(String userId) {
    final normalized = userId.trim().isEmpty ? 'guest' : userId.trim();
    return '$_keyPrefix$normalized';
  }

  Future<List<AiInsightHistoryEntry>> loadHistory(String userId) async {
    final key = storageKeyForUser(userId);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) {
        return List<AiInsightHistoryEntry>.from(
          _memoryFallback[key] ?? const <AiInsightHistoryEntry>[],
        );
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <AiInsightHistoryEntry>[];
      final entries = decoded
          .whereType<Map>()
          .map((m) => AiInsightHistoryEntry.fromJson(Map<String, dynamic>.from(m)))
          .where((e) => e.insight.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
      final capped = entries.take(maxEntriesPerUser).toList();
      _memoryFallback[key] = capped;
      return capped;
    } catch (_) {
      return List<AiInsightHistoryEntry>.from(
        _memoryFallback[key] ?? const <AiInsightHistoryEntry>[],
      );
    }
  }

  Future<List<AiInsightHistoryEntry>> addEntry(
    String userId,
    AiInsightHistoryEntry entry,
  ) async {
    final key = storageKeyForUser(userId);
    final current = await loadHistory(userId);
    final trimmed = entry.insight.trim();
    if (trimmed.isEmpty) return current;

    // Deduplicate consecutive identical insight text
    if (current.isNotEmpty && current.first.insight.trim() == trimmed) {
      return current;
    }

    final updated = <AiInsightHistoryEntry>[entry, ...current]
        .take(maxEntriesPerUser)
        .toList();
    _memoryFallback[key] = updated;
    await _persist(key, updated);
    return updated;
  }

  Future<List<AiInsightHistoryEntry>> deleteEntry(
    String userId,
    String entryId,
  ) async {
    final key = storageKeyForUser(userId);
    final current = await loadHistory(userId);
    final updated = current.where((e) => e.id != entryId).toList();
    _memoryFallback[key] = updated;
    await _persist(key, updated);
    return updated;
  }

  Future<void> clearHistory(String userId) async {
    final key = storageKeyForUser(userId);
    _memoryFallback.remove(key);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } catch (_) {}
  }

  Future<void> _persist(
    String key,
    List<AiInsightHistoryEntry> entries,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
      await prefs.setString(key, encoded);
    } catch (_) {
      // Keep memory fallback when SharedPreferences is unavailable.
    }
  }
}
