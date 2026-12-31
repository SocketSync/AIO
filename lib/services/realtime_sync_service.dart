import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

/// Subscribes to Supabase Realtime `postgres_changes` across all core FinWise
/// tables so changes made on Web or another mobile device update automatically.
///
/// Safely no-ops when Supabase is unconfigured or inside widget tests.
class RealtimeSyncService {
  static final RealtimeSyncService _instance = RealtimeSyncService._internal();
  factory RealtimeSyncService() => _instance;
  RealtimeSyncService._internal();

  static const Duration _debounceDuration = Duration(milliseconds: 350);

  RealtimeChannel? _channel;
  String? _activeUserId;

  Timer? _txDebounce;
  Timer? _goalsDebounce;
  Timer? _extDebounce;
  Timer? _profileDebounce;

  bool get isSubscribed => _channel != null && _activeUserId != null;
  String? get activeUserId => _activeUserId;

  void startForUser({
    required String userId,
    required VoidCallback onTransactionsChanged,
    required VoidCallback onGoalsChanged,
    required VoidCallback onExtensionsChanged,
    VoidCallback? onProfileChanged,
  }) {
    final trimmed = userId.trim();
    if (trimmed.isEmpty) {
      stop();
      return;
    }

    final client = SupabaseService().client;
    if (client == null) {
      // Unconfigured / offline / widget test environment — safe no-op.
      return;
    }

    if (_activeUserId == trimmed && _channel != null) {
      return;
    }

    stop();
    _activeUserId = trimmed;

    void schedule(Timer? current, void Function(Timer) setter, VoidCallback cb) {
      current?.cancel();
      setter(Timer(_debounceDuration, cb));
    }

    try {
      final channel = client.channel('finwise_sync_$trimmed');
      final userFilter = PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'user_id',
        value: trimmed,
      );
      final profileFilter = PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'id',
        value: trimmed,
      );

      channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'transactions',
        filter: userFilter,
        callback: (_) => schedule(_txDebounce, (t) => _txDebounce = t, onTransactionsChanged),
      );
      channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'savings_goals',
        filter: userFilter,
        callback: (_) => schedule(_goalsDebounce, (t) => _goalsDebounce = t, onGoalsChanged),
      );
      for (final extTable in const [
        'trip_groups',
        'trip_group_transactions',
        'transaction_split_offsets',
        'investment_holdings',
      ]) {
        channel.onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: extTable,
          filter: userFilter,
          callback: (_) => schedule(_extDebounce, (t) => _extDebounce = t, onExtensionsChanged),
        );
      }
      if (onProfileChanged != null) {
        channel.onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'profiles',
          filter: profileFilter,
          callback: (_) => schedule(
            _profileDebounce,
            (t) => _profileDebounce = t,
            onProfileChanged,
          ),
        );
      }

      channel.subscribe((status, [error]) {
        if (error != null) {
          debugPrint('[RealtimeSyncService] channel notice ($status): $error');
        }
      });

      _channel = channel;
    } catch (e) {
      debugPrint('[RealtimeSyncService] failed to subscribe: $e');
      _activeUserId = null;
      _channel = null;
    }
  }

  void stop() {
    _txDebounce?.cancel();
    _txDebounce = null;
    _goalsDebounce?.cancel();
    _goalsDebounce = null;
    _extDebounce?.cancel();
    _extDebounce = null;
    _profileDebounce?.cancel();
    _profileDebounce = null;

    final ch = _channel;
    _channel = null;
    _activeUserId = null;

    if (ch != null) {
      try {
        SupabaseService().client?.removeChannel(ch);
      } catch (_) {}
    }
  }
}
