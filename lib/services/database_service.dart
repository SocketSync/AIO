import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_record.dart';
import '../models/user_profile.dart';
import 'supabase_service.dart';
import 'supabase_timeout.dart';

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

  // In-memory cache storage for local testing, fallback, and high-speed responsiveness
  final Map<String, List<TransactionRecord>> _userTransactions = {};
  final Map<String, UserProfile> _userProfiles = {};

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
        final data = await SupabaseQueryHelper.runWithTimeout(
          () => client.from('profiles').select().eq('id', userId).maybeSingle(),
          operation: 'Load profile',
        );

        if (data != null) {
          final profile = UserProfile.fromJson(data);
          _userProfiles[userId] = profile;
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
          await SupabaseQueryHelper.runWithTimeout(
            () => client.from('profiles').upsert({
              'id': userId,
              'email': email,
              'display_name': displayName,
              'avatar_url': photoUrl,
              'currency': 'RM',
              'monthly_budget': 2500.00,
            }),
            operation: 'Initialize profile',
          );
          _userProfiles[userId] = newProfile;
          return newProfile;
        }
      } catch (e) {
        debugPrint('[DatabaseService] Supabase profile fetch notice: $e');
      }
    }

    await Future.delayed(const Duration(milliseconds: 150));
    if (!_userProfiles.containsKey(userId)) {
      final defaultPhone = phone ?? '';
      final defaultOccupation = occupation ?? '';
      _userProfiles[userId] = UserProfile(
        id: userId,
        email: email,
        displayName: displayName,
        avatarUrl: photoUrl,
        phone: defaultPhone,
        occupation: defaultOccupation,
        currency: 'RM',
        monthlyBudget: 2500.00,
      );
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
    if (userId == '00000000-0000-4000-8000-000000000001' ||
        email.trim().toLowerCase() == 'demo@finwise-app.xyz') {
      throw StateError(
        'Demo account profile cannot be altered. The demo profile is read-only.',
      );
    }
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
        await SupabaseQueryHelper.runWithTimeout(
          () => client.from('profiles').upsert({'id': userId, ...updateMap}),
          operation: 'Update profile',
        );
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
    return updated;
  }

  /// AIO-127: Update user display currency preference in Supabase and local profile cache.
  Future<UserProfile?> updateCurrencyPreference(
      String userId, String newCurrency) async {
    if (userId == '00000000-0000-4000-8000-000000000001') {
      throw StateError('Demo account profile currency cannot be modified.');
    }
    final normalized = newCurrency.trim().toUpperCase();
    final client = _supabaseService.client;
    if (client != null) {
      try {
        await SupabaseQueryHelper.runWithTimeout(
          () => client
              .from('profiles')
              .update({'currency': normalized}).eq('id', userId),
          operation: 'Update currency preference',
        );
      } catch (e) {
        debugPrint('[DatabaseService] Supabase currency update notice: $e');
      }
    }

    if (_userProfiles.containsKey(userId)) {
      _userProfiles[userId] = _userProfiles[userId]!.copyWith(
        currency: normalized,
      );
      return _userProfiles[userId];
    }
    return null;
  }

  /// AIO-128: Update user monthly budget preference in Supabase and local profile cache.
  Future<UserProfile> updateMonthlyBudget(
      String userId, double newBudget) async {
    if (userId == '00000000-0000-4000-8000-000000000001') {
      throw StateError('Demo account profile budget cannot be modified.');
    }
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
      return _userProfiles[userId]!;
    }
    throw Exception('User profile not found');
  }

  /// AIO-134: READ — Fetch transactions from Supabase with automatic local in-memory cache fallback for offline access.
  Future<List<TransactionRecord>> getTransactions(String userId) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        final List<dynamic> response = await SupabaseQueryHelper.runWithTimeout(
          () => client
              .from('transactions')
              .select()
              .eq('user_id', userId)
              .order('transaction_date', ascending: false),
          operation: 'Fetch transactions',
        );

        if (response.isNotEmpty) {
          final items = response
              .map((item) =>
                  TransactionRecord.fromJson(item as Map<String, dynamic>))
              .toList();
          _userTransactions[userId] = items;
          return items;
        }
      } on SupabaseTimeoutException {
        rethrow;
      } catch (e) {
        debugPrint('[DatabaseService] Supabase query notice: $e');
      }
    }

    await Future.delayed(const Duration(milliseconds: 200));
    _seedDefaultTransactionsIfEmpty(userId);

    final list = _userTransactions[userId] ?? [];
    list.sort((a, b) => b.date.compareTo(a.date));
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
        Map<String, dynamic> inserted;
        try {
          inserted = await SupabaseQueryHelper.runWithTimeout(
            () => client.from('transactions').insert(payload).select().single(),
            operation: 'Create transaction',
          );
        } catch (colErr) {
          final errStr = colErr.toString();
          if (errStr.contains('receipt_items') ||
              errStr.contains('account_type') ||
              errStr.contains('account_name') ||
              errStr.contains('PGRST204')) {
            payload.remove('receipt_items');
            payload.remove('account_type');
            payload.remove('account_name');
            inserted = await client
                .from('transactions')
                .insert(payload)
                .select()
                .single()
                .timeout(const Duration(seconds: 10));
          } else {
            rethrow;
          }
        }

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

    if (client != null) {
      try {
        final payload = updatedRecord.toSupabaseMap();
        payload.remove('id');
        try {
          await SupabaseQueryHelper.runWithTimeout(
            () => client
                .from('transactions')
                .update(payload)
                .eq('id', updatedRecord.id)
                .eq('user_id', userId),
            operation: 'Update transaction',
          );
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
                .eq('id', updatedRecord.id)
                .eq('user_id', userId)
                .timeout(const Duration(seconds: 10));
          } else {
            rethrow;
          }
        }
        debugPrint(
            '[DatabaseService:Supabase] Updated transaction: ${updatedRecord.title}');
        // Force Cloud Refresh immediately
        await getTransactions(userId);
      } catch (e) {
        debugPrint('[DatabaseService] Supabase update notice: $e');
      }
    }

    await Future.delayed(const Duration(milliseconds: 200));
    final list = _userTransactions[userId];

    if (list != null) {
      final index = list.indexWhere((t) => t.id == updatedRecord.id);
      if (index != -1) {
        list[index] = updatedRecord.copyWith(updatedAt: DateTime.now());
        debugPrint(
            '[DatabaseService:Local] Updated transaction: ${updatedRecord.title}');
        return list[index];
      }
    }
    throw Exception('Transaction record not found: ${updatedRecord.id}');
  }

  /// DELETE: Remove transaction
  Future<bool> deleteTransaction(String transactionId, String userId) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        await SupabaseQueryHelper.runWithTimeout(
          () => client
              .from('transactions')
              .delete()
              .eq('id', transactionId)
              .eq('user_id', userId),
          operation: 'Delete transaction',
        );
        debugPrint(
            '[DatabaseService:Supabase] Deleted transaction: $transactionId');
        // Force Cloud Refresh immediately
        await getTransactions(userId);
      } catch (e) {
        debugPrint('[DatabaseService] Supabase delete error: $e');
        rethrow;
      }
    }

    await Future.delayed(const Duration(milliseconds: 200));
    final list = _userTransactions[userId];

    if (list != null) {
      final initialCount = list.length;
      list.removeWhere((t) => t.id == transactionId);
      final removed = list.length < initialCount;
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
  }

  /// Remove every in-memory user cache when ending a local session.
  void clearLocalCache() {
    _userTransactions.clear();
    _userProfiles.clear();
  }
}
