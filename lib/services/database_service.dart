import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_record.dart';
import '../models/user_profile.dart';
import 'offline_cache_service.dart';
import 'supabase_service.dart';

/// Data access layer coordinating Supabase PostgreSQL queries and a per-user
/// in-memory cache fallback.
///
/// Interacts with `public.profiles`, `public.categories`, and
/// `public.transactions`, relying on Supabase Row-Level Security (`auth.uid()`)
/// for owner-scoped isolation and falling back to partitioned in-memory maps
/// when Supabase credentials are not configured.
///
/// Provides transaction read, create, update, and delete operations through
/// the configured backend or local cache.
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  final _uuid = const Uuid();
  final SupabaseService _supabaseService = SupabaseService();
  final OfflineCacheService _offlineCache = OfflineCacheService();

  // In-memory cache storage for local testing, fallback, and high-speed responsiveness
  final Map<String, List<TransactionRecord>> _userTransactions = {};
  final Map<String, UserProfile> _userProfiles = {};

  /// Returns the latest offline cache sync timestamp for [userId], if any.
  Future<DateTime?> lastSyncedAt(String userId) =>
      _offlineCache.getLastSyncedAt(userId);

  /// Flushes queued offline transaction mutations to Supabase when online.
  Future<int> syncPendingOperations(String userId) async {
    final client = _supabaseService.client;
    if (client == null || userId.isEmpty) return 0;

    final pending = await _offlineCache.loadPendingOperations(userId);
    if (pending.isEmpty) return 0;

    final remaining = <PendingOfflineOperation>[];
    int syncedCount = 0;

    for (final op in pending) {
      try {
        switch (op.type) {
          case OfflineMutationType.create:
            if (op.transactionJson != null) {
              final tx = validateAndSanitizeTransaction(
                TransactionRecord.fromJson(op.transactionJson!),
              );
              final payload = tx.toSupabaseMap()..remove('id');
              await _insertWithColumnFallback(client, payload);
            }
            syncedCount++;
          case OfflineMutationType.update:
            if (op.transactionJson != null) {
              final tx = validateAndSanitizeTransaction(
                TransactionRecord.fromJson(op.transactionJson!),
              );
              final payload = tx.toSupabaseMap()..remove('id');
              await _updateWithColumnFallback(client, payload, tx.id, userId);
            }
            syncedCount++;
          case OfflineMutationType.delete:
            await client
                .from('transactions')
                .delete()
                .eq('id', op.transactionId)
                .eq('user_id', userId)
                .timeout(const Duration(seconds: 10));
            syncedCount++;
        }
      } catch (e) {
        debugPrint('[DatabaseService] Pending sync deferred (${op.id}): $e');
        remaining.add(op);
      }
    }

    await _offlineCache.savePendingOperations(userId, remaining);
    return syncedCount;
  }

  Future<Map<String, dynamic>> _insertWithColumnFallback(
    dynamic client,
    Map<String, dynamic> payload,
  ) async {
    try {
      return await client
          .from('transactions')
          .insert(payload)
          .select()
          .single()
          .timeout(const Duration(seconds: 10));
    } catch (colErr) {
      final errStr = colErr.toString();
      if (errStr.contains('receipt_items') ||
          errStr.contains('account_type') ||
          errStr.contains('account_name') ||
          errStr.contains('PGRST204')) {
        payload.remove('receipt_items');
        payload.remove('account_type');
        payload.remove('account_name');
        return await client
            .from('transactions')
            .insert(payload)
            .select()
            .single()
            .timeout(const Duration(seconds: 10));
      }
      rethrow;
    }
  }

  Future<void> _updateWithColumnFallback(
    dynamic client,
    Map<String, dynamic> payload,
    String txId,
    String userId,
  ) async {
    try {
      await client
          .from('transactions')
          .update(payload)
          .eq('id', txId)
          .eq('user_id', userId)
          .timeout(const Duration(seconds: 10));
    } catch (colErr) {
      final errStr = colErr.toString();
      if (errStr.contains('receipt_items') ||
          errStr.contains('account_type') ||
          errStr.contains('account_name') ||
          errStr.contains('PGRST204')) {
        payload.remove('receipt_items');
        payload.remove('account_type');
        payload.remove('account_name');
        await client
            .from('transactions')
            .update(payload)
            .eq('id', txId)
            .eq('user_id', userId)
            .timeout(const Duration(seconds: 10));
      } else {
        rethrow;
      }
    }
  }

  String? get supabaseUrl => SupabaseService.supabaseUrl;
  String? get supabaseAnonKey => SupabaseService.supabaseAnonKey;

  bool get isBackendConfigured => SupabaseService.isConfigured;

  /// Seed initial realistic transactions for user (strictly isolated per user ID)
  void _seedDefaultTransactionsIfEmpty(String userId) {
    if (_userTransactions.containsKey(userId) &&
        _userTransactions[userId]!.isNotEmpty) {
      return;
    }

    final now = DateTime.now();
    // Secondary partition transactions for multi-user isolation tests
    if (userId == '00000000-0000-4000-8000-000000000002') {
      _userTransactions[userId] = [
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'Consulting Retainer Monthly',
          amount: 6200.00,
          type: TransactionType.income,
          categoryId: 'salary',
          date: DateTime(now.year, now.month, 1),
          notes: 'Tech architecture advisory retainer',
        ),
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'Home Office Monitor & Stand',
          amount: 340.00,
          type: TransactionType.expense,
          categoryId: 'shopping',
          date: now.subtract(const Duration(days: 1)),
          notes: 'Ergonomic dual arm monitor mount',
        ),
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'Organic Market Supplies',
          amount: 185.00,
          type: TransactionType.expense,
          categoryId: 'groceries',
          date: now.subtract(const Duration(days: 2)),
          notes: 'Fresh organic greens, artisanal sourdough',
        ),
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'Cloud Infrastructure Hosting',
          amount: 90.00,
          type: TransactionType.expense,
          categoryId: 'bills_utilities',
          date: now.subtract(const Duration(days: 3)),
          notes: 'AWS and Supabase production tier',
        ),
      ];
      return;
    }

    // Default seeded transactions for Demo Finwise or general evaluation
    if (userId == 'test_user_sprint1' ||
        userId.contains('demo') ||
        userId == '00000000-0000-4000-8000-000000000001' ||
        userId.isEmpty) {
      final defaultList = [
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'Monthly Tech Salary',
          amount: 4800.00,
          type: TransactionType.income,
          categoryId: 'salary',
          date: DateTime(now.year, now.month, 1),
          notes: 'Monthly direct deposit paycheck',
        ),
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'AEON Mall Supermarket & Footwear',
          amount: 224.00,
          type: TransactionType.expense,
          categoryId: 'shopping',
          date: now.subtract(const Duration(days: 5)),
          notes: 'Nike Sneakers and Colgate Toothpaste',
          receiptItems: const [
            {
              'item_name': 'Nike Sneakers',
              'price': 199.00,
              'quantity': 1,
              'category': 'Clothing'
            },
            {
              'item_name': 'Colgate Toothpaste',
              'price': 12.50,
              'quantity': 2,
              'category': 'Groceries'
            },
          ],
        ),
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'Village Grocer Weekly',
          amount: 142.50,
          type: TransactionType.expense,
          categoryId: 'groceries',
          date: now.subtract(const Duration(days: 1)),
          notes: 'Fresh vegetables, milk, eggs, pantry staples',
          receiptItems: const [
            {
              'item_name': 'Organic Bananas',
              'price': 14.50,
              'quantity': 1,
              'category': 'Groceries'
            },
            {
              'item_name': 'Farm Fresh Milk 2L',
              'price': 18.90,
              'quantity': 2,
              'category': 'Groceries'
            },
            {
              'item_name': 'Artisan Sourdough Loaf',
              'price': 16.00,
              'quantity': 1,
              'category': 'Groceries'
            },
          ],
        ),
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'JD Sports Mid Valley',
          amount: 189.00,
          type: TransactionType.expense,
          categoryId: 'shopping',
          date: now.subtract(const Duration(days: 2)),
          notes: 'Casual running shoes & socks',
          receiptItems: const [
            {
              'item_name': 'Casual Running Shoes',
              'price': 169.00,
              'quantity': 1,
              'category': 'Clothing'
            },
            {
              'item_name': 'Athletic Crew Socks',
              'price': 20.00,
              'quantity': 1,
              'category': 'Clothing'
            },
          ],
        ),
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'Coffee & Breakfast Bistro',
          amount: 28.00,
          type: TransactionType.expense,
          categoryId: 'food_dining',
          date: now.subtract(const Duration(hours: 4)),
          notes: 'Americano & sourdough toast',
          receiptItems: const [
            {
              'item_name': 'Americano Coffee',
              'price': 12.00,
              'quantity': 1,
              'category': 'Food & Dining'
            },
            {
              'item_name': 'Sourdough Toast',
              'price': 16.00,
              'quantity': 1,
              'category': 'Food & Dining'
            },
          ],
        ),
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'Electricity & Water Bill',
          amount: 115.80,
          type: TransactionType.expense,
          categoryId: 'bills_utilities',
          date: now.subtract(const Duration(days: 3)),
          notes: 'Monthly utility auto-debit',
        ),
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'Freelance Mobile UI Design',
          amount: 750.00,
          type: TransactionType.income,
          categoryId: 'freelance',
          date: now.subtract(const Duration(days: 4)),
          notes: 'Completed wireframe milestones',
        ),
        TransactionRecord(
          id: _uuid.v4(),
          userId: userId,
          title: 'Touch N Go / Transit Reload',
          amount: 50.00,
          type: TransactionType.expense,
          categoryId: 'transportation',
          date: now.subtract(const Duration(days: 6)),
          notes: 'MRT transit weekly commute reload',
        ),
      ];

      _userTransactions[userId] = defaultList;
      return;
    }

    // Brand-new registered user: start with an empty, dedicated database partition
    _userTransactions[userId] = [];
  }

  /// Get user profile (from Supabase or local cache)
  Future<UserProfile> getUserProfile({
    required String userId,
    required String email,
    required String displayName,
    String? photoUrl,
    String? phone,
    String? occupation,
  }) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        final data = await client
            .from('profiles')
            .select()
            .eq('id', userId)
            .maybeSingle()
            .timeout(const Duration(seconds: 10));

        if (data != null) {
          final profile = UserProfile.fromJson(data);
          _userProfiles[userId] = profile;
          await _offlineCache.saveProfile(userId, profile);
          return profile;
        } else {
          // Create profile in Supabase
          final defaultPhone = phone ?? '';
          final defaultOccupation = occupation ?? '';
          final newProfile = UserProfile(
            id: userId,
            email: email,
            displayName: displayName,
            avatarUrl: photoUrl,
            phone: defaultPhone,
            occupation: defaultOccupation,
            currency: 'RM',
            monthlyBudget: 2500.00,
          );
          await client.from('profiles').upsert({
            'id': userId,
            'email': email,
            'display_name': displayName,
            'avatar_url': photoUrl,
            'currency': 'RM',
            'monthly_budget': 2500.00,
          }).timeout(const Duration(seconds: 10));
          _userProfiles[userId] = newProfile;
          await _offlineCache.saveProfile(userId, newProfile);
          return newProfile;
        }
      } catch (e) {
        debugPrint('[DatabaseService] Supabase profile fetch notice: $e');
      }
    }

    await Future.delayed(const Duration(milliseconds: 150));
    if (!_userProfiles.containsKey(userId)) {
      final cachedProfile = await _offlineCache.loadProfile(userId);
      if (cachedProfile != null) {
        _userProfiles[userId] = cachedProfile;
        return cachedProfile;
      }
      final defaultPhone = phone ?? '';
      final defaultOccupation = occupation ?? '';
      final profile = UserProfile(
        id: userId,
        email: email,
        displayName: displayName,
        avatarUrl: photoUrl,
        phone: defaultPhone,
        occupation: defaultOccupation,
        currency: 'RM',
        monthlyBudget: 2500.00,
      );
      _userProfiles[userId] = profile;
      await _offlineCache.saveProfile(userId, profile);
    }
    return _userProfiles[userId]!;
  }

  /// Update full user profile in Supabase & local cache
  Future<UserProfile> updateFullUserProfile({
    required String userId,
    required String displayName,
    required String email,
    String? phone,
    String? occupation,
    String? avatarUrl,
    String? currency,
    double? monthlyBudget,
    String? username,
    String? bio,
    String? themePreference,
    bool? aiInsightsEnabled,
    bool? overspendingAlertsEnabled,
  }) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        final updateMap = <String, dynamic>{
          'display_name': displayName,
          'email': email,
          if (avatarUrl != null) 'avatar_url': avatarUrl,
          if (currency != null) 'currency': currency,
          if (monthlyBudget != null) 'monthly_budget': monthlyBudget,
          if (phone != null) 'phone': phone,
          if (occupation != null) 'occupation': occupation,
          if (username != null) 'username': username,
          if (bio != null) 'bio': bio,
          if (themePreference != null) 'theme_preference': themePreference,
          if (aiInsightsEnabled != null)
            'ai_insights_enabled': aiInsightsEnabled,
          if (overspendingAlertsEnabled != null)
            'overspending_alerts_enabled': overspendingAlertsEnabled,
        };
        await client.from('profiles').upsert(
            {'id': userId, ...updateMap}).timeout(const Duration(seconds: 10));
      } catch (e) {
        debugPrint('[DatabaseService] Supabase full profile update notice: $e');
      }
    }

    await Future.delayed(const Duration(milliseconds: 100));
    final current = _userProfiles[userId];
    final updated = (current != null)
        ? current.copyWith(
            displayName: displayName,
            email: email,
            phone: phone ?? current.phone,
            occupation: occupation ?? current.occupation,
            avatarUrl: avatarUrl ?? current.avatarUrl,
            currency: currency ?? current.currency,
            monthlyBudget: monthlyBudget ?? current.monthlyBudget,
            username: username ?? current.username,
            bio: bio ?? current.bio,
            themePreference: themePreference ?? current.themePreference,
            aiInsightsEnabled: aiInsightsEnabled ?? current.aiInsightsEnabled,
            overspendingAlertsEnabled:
                overspendingAlertsEnabled ?? current.overspendingAlertsEnabled,
          )
        : UserProfile(
            id: userId,
            email: email,
            displayName: displayName,
            phone: phone,
            occupation: occupation,
            avatarUrl: avatarUrl,
            currency: currency ?? 'RM',
            monthlyBudget: monthlyBudget ?? 2500.00,
            username: username ?? '',
            bio: bio ?? '',
            themePreference: themePreference ?? 'system',
            aiInsightsEnabled: aiInsightsEnabled ?? true,
            overspendingAlertsEnabled: overspendingAlertsEnabled ?? true,
          );
    _userProfiles[userId] = updated;
    await _offlineCache.saveProfile(userId, updated);
    return updated;
  }

  /// AIO-128: Update user monthly budget preference in Supabase and local profile cache.
  Future<UserProfile> updateMonthlyBudget(
      String userId, double newBudget) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        await client
            .from('profiles')
            .update({'monthly_budget': newBudget})
            .eq('id', userId)
            .timeout(const Duration(seconds: 10));
      } catch (e) {
        debugPrint('[DatabaseService] Supabase budget update notice: $e');
      }
    }

    await Future.delayed(const Duration(milliseconds: 150));
    if (_userProfiles.containsKey(userId)) {
      _userProfiles[userId] = _userProfiles[userId]!.copyWith(
        monthlyBudget: newBudget,
      );
      await _offlineCache.saveProfile(userId, _userProfiles[userId]!);
      return _userProfiles[userId]!;
    }
    throw Exception('User profile not found');
  }

  /// AIO-134 / AIO-52: READ — Fetch transactions from Supabase, reconciling
  /// offline edits and persisting to [OfflineCacheService] for offline access.
  Future<List<TransactionRecord>> getTransactions(String userId) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        await syncPendingOperations(userId);
        final List<dynamic> response = await client
            .from('transactions')
            .select()
            .eq('user_id', userId)
            .order('transaction_date', ascending: false)
            .timeout(const Duration(seconds: 10));

        if (response.isNotEmpty) {
          final remoteItems = response
              .map((item) =>
                  TransactionRecord.fromJson(item as Map<String, dynamic>))
              .toList();
          final pendingOps = await _offlineCache.loadPendingOperations(userId);
          final pendingDeletedIds = pendingOps
              .where((o) => o.type == OfflineMutationType.delete)
              .map((o) => o.transactionId)
              .toSet();
          final localCached =
              _userTransactions[userId] ?? await _offlineCache.loadTransactions(userId) ?? const [];
          final pendingLocalWrites = pendingOps
              .where((o) => o.type != OfflineMutationType.delete)
              .map((o) => o.transactionId)
              .toSet();
          final localCandidates = localCached
              .where((t) => pendingLocalWrites.contains(t.id))
              .toList();

          final merged = OfflineCacheService.reconcileTransactions(
            remote: remoteItems,
            local: localCandidates,
            pendingDeletedIds: pendingDeletedIds,
          );
          _userTransactions[userId] = merged;
          await _offlineCache.saveTransactions(userId, merged);
          return List.from(merged);
        }
      } catch (e) {
        debugPrint('[DatabaseService] Supabase query notice: $e');
      }
    }

    await Future.delayed(const Duration(milliseconds: 200));
    if (!_userTransactions.containsKey(userId) ||
        _userTransactions[userId]!.isEmpty) {
      final cached = await _offlineCache.loadTransactions(userId);
      if (cached != null && cached.isNotEmpty) {
        _userTransactions[userId] = cached;
      } else {
        _seedDefaultTransactionsIfEmpty(userId);
      }
    }

    final list = _userTransactions[userId] ?? [];
    list.sort((a, b) => b.date.compareTo(a.date));
    await _offlineCache.saveTransactions(userId, list);
    return List.from(list);
  }

  /// AIO-139: Validate and sanitize user-provided transaction text fields (strip angle brackets, trim, and cap length).
  TransactionRecord validateAndSanitizeTransaction(TransactionRecord tx) {
    if (tx.amount.isNaN ||
        tx.amount.isInfinite ||
        tx.amount <= 0 ||
        tx.amount > 1000000000) {
      throw ArgumentError(
          'Transaction amount must be a positive number greater than 0.');
    }
    final sanitizedTitle =
        tx.title.trim().replaceAll('<', '').replaceAll('>', '');
    if (sanitizedTitle.isEmpty) {
      throw ArgumentError('Transaction title cannot be empty.');
    }
    final sanitizedNotes =
        tx.notes?.trim().replaceAll('<', '').replaceAll('>', '');
    return tx.copyWith(
      title: sanitizedTitle.length > 150
          ? sanitizedTitle.substring(0, 150)
          : sanitizedTitle,
      notes: sanitizedNotes,
    );
  }

  /// CREATE: Insert transaction into Supabase (or local store)
  Future<TransactionRecord> createTransaction(
      TransactionRecord rawTransaction) async {
    final transaction = validateAndSanitizeTransaction(rawTransaction);
    final client = _supabaseService.client;
    final userId = transaction.userId;

    if (client != null) {
      try {
        final payload = transaction.toSupabaseMap();
        // Remove local ID so Supabase generates UUID automatically on INSERT!
        payload.remove('id');
        final inserted = await _insertWithColumnFallback(client, payload);

        final created = TransactionRecord.fromJson(inserted);
        // Force Cloud Refresh immediately to confirm database state
        await getTransactions(userId);
        debugPrint(
            '[DatabaseService:Supabase] Created transaction: ${created.title} - RM ${created.amount}');
        return created;
      } catch (e) {
        debugPrint(
            '[DatabaseService] Supabase create error: $e, using local storage.');
      }
    }

    await Future.delayed(const Duration(milliseconds: 200));
    final newRecord = transaction.id.isEmpty
        ? transaction.copyWith(id: _uuid.v4())
        : transaction;

    if (!_userTransactions.containsKey(userId)) {
      _userTransactions[userId] = [];
    }

    _userTransactions[userId]!.insert(0, newRecord);
    await _offlineCache.saveTransactions(userId, _userTransactions[userId]!);
    if (client != null) {
      await _offlineCache.enqueueOperation(
        PendingOfflineOperation(
          id: _uuid.v4(),
          userId: userId,
          type: OfflineMutationType.create,
          transactionId: newRecord.id,
          transactionJson: newRecord.toJson(),
        ),
      );
    }
    debugPrint(
        '[DatabaseService:Local] Created transaction: ${newRecord.title} - RM ${newRecord.amount}');
    return newRecord;
  }

  /// UPDATE: Modify existing transaction
  Future<TransactionRecord> updateTransaction(
      TransactionRecord rawUpdatedRecord) async {
    final updatedRecord = validateAndSanitizeTransaction(rawUpdatedRecord);
    final client = _supabaseService.client;
    final userId = updatedRecord.userId;

    bool syncedRemote = false;
    if (client != null) {
      try {
        final payload = updatedRecord.toSupabaseMap();
        payload.remove('id');
        await _updateWithColumnFallback(client, payload, updatedRecord.id, userId);
        debugPrint(
            '[DatabaseService:Supabase] Updated transaction: ${updatedRecord.title}');
        syncedRemote = true;
        // Force Cloud Refresh immediately
        await getTransactions(userId);
      } catch (e) {
        debugPrint('[DatabaseService] Supabase update notice: $e');
      }
    }

    await Future.delayed(const Duration(milliseconds: 200));
    final list = _userTransactions.putIfAbsent(userId, () => []);
    final savedRecord = updatedRecord.copyWith(updatedAt: DateTime.now());
    final index = list.indexWhere((t) => t.id == updatedRecord.id);
    if (index != -1) {
      list[index] = savedRecord;
    } else {
      list.insert(0, savedRecord);
    }
    list.sort((a, b) => b.date.compareTo(a.date));
    await _offlineCache.saveTransactions(userId, list);
    if (client != null && !syncedRemote) {
      await _offlineCache.enqueueOperation(
        PendingOfflineOperation(
          id: _uuid.v4(),
          userId: userId,
          type: OfflineMutationType.update,
          transactionId: savedRecord.id,
          transactionJson: savedRecord.toJson(),
        ),
      );
    }
    debugPrint(
        '[DatabaseService:Local] Updated transaction: ${updatedRecord.title}');
    return savedRecord;
  }

  /// DELETE: Remove transaction
  Future<bool> deleteTransaction(String transactionId, String userId) async {
    final client = _supabaseService.client;
    bool syncedRemote = false;
    if (client != null) {
      try {
        await client
            .from('transactions')
            .delete()
            .eq('id', transactionId)
            .eq('user_id', userId)
            .timeout(const Duration(seconds: 10));
        debugPrint(
            '[DatabaseService:Supabase] Deleted transaction: $transactionId');
        syncedRemote = true;
        // Force Cloud Refresh immediately
        await getTransactions(userId);
      } catch (e) {
        debugPrint('[DatabaseService] Supabase delete notice: $e');
      }
    }

    await Future.delayed(const Duration(milliseconds: 200));
    final list = _userTransactions[userId];

    if (list != null) {
      final initialCount = list.length;
      list.removeWhere((t) => t.id == transactionId);
      final removed = list.length < initialCount;
      await _offlineCache.saveTransactions(userId, list);
      if (removed && client != null && !syncedRemote) {
        await _offlineCache.enqueueOperation(
          PendingOfflineOperation(
            id: _uuid.v4(),
            userId: userId,
            type: OfflineMutationType.delete,
            transactionId: transactionId,
          ),
        );
      }
      debugPrint(
          '[DatabaseService:Local] Deleted transaction ($transactionId): $removed');
      return removed;
    }
    return false;
  }

  /// Delete all local cached records for a user upon account deletion
  Future<void> deleteUserRecords(String userId) async {
    _userTransactions.remove(userId);
    _userProfiles.remove(userId);
    await _offlineCache.clearUserCache(userId);
  }

  /// Clear all in-memory user caches upon sign-out (AIO-88).
  void clearAllLocalCaches() {
    _userTransactions.clear();
    _userProfiles.clear();
    unawaited(_offlineCache.clearAllCaches());
  }
}
