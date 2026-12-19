import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_record.dart';
import '../models/user_profile.dart';

/// Type of queued offline transaction mutation awaiting cloud sync.
enum OfflineMutationType {
  create,
  update,
  delete,
}

/// Queued offline mutation record stored until Supabase connectivity resumes.
class PendingOfflineOperation {
  final String id;
  final String userId;
  final OfflineMutationType type;
  final String transactionId;
  final Map<String, dynamic>? transactionJson;
  final DateTime queuedAt;

  PendingOfflineOperation({
    required this.id,
    required this.userId,
    required this.type,
    required this.transactionId,
    this.transactionJson,
    DateTime? queuedAt,
  }) : queuedAt = queuedAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type.name,
      'transaction_id': transactionId,
      'transaction_json': transactionJson,
      'queued_at': queuedAt.toIso8601String(),
    };
  }

  factory PendingOfflineOperation.fromJson(Map<String, dynamic> json) {
    final typeName = (json['type'] ?? 'create').toString();
    final type = OfflineMutationType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => OfflineMutationType.create,
    );
    return PendingOfflineOperation(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      type: type,
      transactionId: (json['transaction_id'] ?? '').toString(),
      transactionJson: json['transaction_json'] is Map
          ? Map<String, dynamic>.from(json['transaction_json'] as Map)
          : null,
      queuedAt: json['queued_at'] != null
          ? DateTime.parse(json['queued_at'] as String)
          : DateTime.now(),
    );
  }
}

/// Persistent offline caching and conflict-safe merge helper (AIO-52).
///
/// Stores per-user transaction lists, profiles, sync timestamps (with TTL),
/// and queued offline mutations in [SharedPreferences]. All platform calls
/// are guarded so headless tests without a binding channel degrade cleanly.
class OfflineCacheService {
  static const Duration defaultTtl = Duration(minutes: 30);

  static const String _txPrefix = 'finwise_offline_tx_cache_';
  static const String _profilePrefix = 'finwise_offline_profile_cache_';
  static const String _syncTsPrefix = 'finwise_offline_sync_ts_';
  static const String _pendingOpsPrefix = 'finwise_offline_pending_ops_';

  final Future<SharedPreferences?> Function() _prefsLoader;

  OfflineCacheService({
    Future<SharedPreferences?> Function()? prefsLoader,
  }) : _prefsLoader = prefsLoader ?? _defaultPrefsLoader;

  static Future<SharedPreferences?> _defaultPrefsLoader() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (e) {
      debugPrint('[OfflineCacheService] SharedPreferences unavailable: $e');
      return null;
    }
  }

  String _txKey(String userId) => '$_txPrefix$userId';
  String _profileKey(String userId) => '$_profilePrefix$userId';
  String _syncTsKey(String userId) => '$_syncTsPrefix$userId';
  String _pendingOpsKey(String userId) => '$_pendingOpsPrefix$userId';

  /// Persist transactions for [userId] and record the latest sync timestamp.
  Future<void> saveTransactions(
    String userId,
    List<TransactionRecord> transactions, {
    DateTime? syncedAt,
  }) async {
    if (userId.isEmpty) return;
    final prefs = await _prefsLoader();
    if (prefs == null) return;
    try {
      final encoded = jsonEncode(transactions.map((t) => t.toJson()).toList());
      await prefs.setString(_txKey(userId), encoded);
      await prefs.setString(
        _syncTsKey(userId),
        (syncedAt ?? DateTime.now()).toIso8601String(),
      );
    } catch (e) {
      debugPrint('[OfflineCacheService] saveTransactions error: $e');
    }
  }

  /// Load cached transactions for [userId], or `null` if none are cached.
  Future<List<TransactionRecord>?> loadTransactions(String userId) async {
    if (userId.isEmpty) return null;
    final prefs = await _prefsLoader();
    if (prefs == null) return null;
    try {
      final raw = prefs.getString(_txKey(userId));
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      final items = decoded
          .whereType<Map>()
          .map((item) =>
              TransactionRecord.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      items.sort((a, b) => b.date.compareTo(a.date));
      return items;
    } catch (e) {
      debugPrint('[OfflineCacheService] loadTransactions error: $e');
      return null;
    }
  }

  /// Persist [profile] for [userId].
  Future<void> saveProfile(String userId, UserProfile profile) async {
    if (userId.isEmpty) return;
    final prefs = await _prefsLoader();
    if (prefs == null) return;
    try {
      await prefs.setString(_profileKey(userId), jsonEncode(profile.toJson()));
    } catch (e) {
      debugPrint('[OfflineCacheService] saveProfile error: $e');
    }
  }

  /// Load cached [UserProfile] for [userId], or `null` if uncached.
  Future<UserProfile?> loadProfile(String userId) async {
    if (userId.isEmpty) return null;
    final prefs = await _prefsLoader();
    if (prefs == null) return null;
    try {
      final raw = prefs.getString(_profileKey(userId));
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return UserProfile.fromJson(Map<String, dynamic>.from(decoded));
    } catch (e) {
      debugPrint('[OfflineCacheService] loadProfile error: $e');
      return null;
    }
  }

  /// Return the last cache write timestamp for [userId], if recorded.
  Future<DateTime?> getLastSyncedAt(String userId) async {
    if (userId.isEmpty) return null;
    final prefs = await _prefsLoader();
    if (prefs == null) return null;
    try {
      final raw = prefs.getString(_syncTsKey(userId));
      if (raw == null || raw.isEmpty) return null;
      return DateTime.tryParse(raw);
    } catch (e) {
      debugPrint('[OfflineCacheService] getLastSyncedAt error: $e');
      return null;
    }
  }

  /// Whether cached transactions for [userId] are still within [ttl].
  Future<bool> isCacheFresh(
    String userId, {
    Duration ttl = defaultTtl,
    DateTime? now,
  }) async {
    final ts = await getLastSyncedAt(userId);
    if (ts == null) return false;
    final reference = now ?? DateTime.now();
    return reference.difference(ts) <= ttl;
  }

  /// Queue a pending offline mutation for [userId], coalescing duplicate IDs.
  Future<void> enqueueOperation(PendingOfflineOperation op) async {
    if (op.userId.isEmpty) return;
    final prefs = await _prefsLoader();
    if (prefs == null) return;
    try {
      final current = await loadPendingOperations(op.userId);
      final filtered = <PendingOfflineOperation>[];
      for (final existing in current) {
        if (existing.transactionId == op.transactionId) {
          // If a locally created item is deleted before ever syncing, drop both.
          if (existing.type == OfflineMutationType.create &&
              op.type == OfflineMutationType.delete) {
            await savePendingOperations(
              op.userId,
              current.where((e) => e.transactionId != op.transactionId).toList(),
            );
            return;
          }
          // Preserve original `create` type if edited offline before syncing.
          if (existing.type == OfflineMutationType.create &&
              op.type == OfflineMutationType.update) {
            filtered.add(
              PendingOfflineOperation(
                id: op.id,
                userId: op.userId,
                type: OfflineMutationType.create,
                transactionId: op.transactionId,
                transactionJson: op.transactionJson,
                queuedAt: op.queuedAt,
              ),
            );
            continue;
          }
          continue;
        }
        filtered.add(existing);
      }
      if (!filtered.any((e) => e.transactionId == op.transactionId)) {
        filtered.add(op);
      }
      await savePendingOperations(op.userId, filtered);
    } catch (e) {
      debugPrint('[OfflineCacheService] enqueueOperation error: $e');
    }
  }

  /// Load all queued offline mutations for [userId].
  Future<List<PendingOfflineOperation>> loadPendingOperations(
      String userId) async {
    if (userId.isEmpty) return const [];
    final prefs = await _prefsLoader();
    if (prefs == null) return const [];
    try {
      final raw = prefs.getString(_pendingOpsKey(userId));
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) =>
              PendingOfflineOperation.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      debugPrint('[OfflineCacheService] loadPendingOperations error: $e');
      return const [];
    }
  }

  /// Replace stored pending operations for [userId].
  Future<void> savePendingOperations(
    String userId,
    List<PendingOfflineOperation> ops,
  ) async {
    if (userId.isEmpty) return;
    final prefs = await _prefsLoader();
    if (prefs == null) return;
    try {
      if (ops.isEmpty) {
        await prefs.remove(_pendingOpsKey(userId));
      } else {
        await prefs.setString(
          _pendingOpsKey(userId),
          jsonEncode(ops.map((o) => o.toJson()).toList()),
        );
      }
    } catch (e) {
      debugPrint('[OfflineCacheService] savePendingOperations error: $e');
    }
  }

  /// Deterministic, conflict-free reconciliation between [remote] and [local]
  /// transaction records using `updatedAt` (newest wins) and [pendingDeletedIds].
  static List<TransactionRecord> reconcileTransactions({
    required List<TransactionRecord> remote,
    required List<TransactionRecord> local,
    Set<String> pendingDeletedIds = const {},
  }) {
    final mergedById = <String, TransactionRecord>{};

    for (final tx in remote) {
      if (pendingDeletedIds.contains(tx.id)) continue;
      mergedById[tx.id] = tx;
    }

    for (final tx in local) {
      if (pendingDeletedIds.contains(tx.id)) continue;
      final existing = mergedById[tx.id];
      if (existing == null) {
        mergedById[tx.id] = tx;
      } else if (tx.updatedAt.isAfter(existing.updatedAt)) {
        mergedById[tx.id] = tx;
      }
    }

    final result = mergedById.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  /// Remove all cached records and pending ops for [userId].
  Future<void> clearUserCache(String userId) async {
    if (userId.isEmpty) return;
    final prefs = await _prefsLoader();
    if (prefs == null) return;
    try {
      await prefs.remove(_txKey(userId));
      await prefs.remove(_profileKey(userId));
      await prefs.remove(_syncTsKey(userId));
      await prefs.remove(_pendingOpsKey(userId));
    } catch (e) {
      debugPrint('[OfflineCacheService] clearUserCache error: $e');
    }
  }

  /// Remove all FinWise offline cache keys across all users.
  Future<void> clearAllCaches() async {
    final prefs = await _prefsLoader();
    if (prefs == null) return;
    try {
      final keys = prefs.getKeys().where(
            (k) =>
                k.startsWith(_txPrefix) ||
                k.startsWith(_profilePrefix) ||
                k.startsWith(_syncTsPrefix) ||
                k.startsWith(_pendingOpsPrefix),
          );
      for (final key in keys.toList()) {
        await prefs.remove(key);
      }
    } catch (e) {
      debugPrint('[OfflineCacheService] clearAllCaches error: $e');
    }
  }
}
