import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/models/user_profile.dart';
import 'package:finwise_app/services/database_service.dart';
import 'package:finwise_app/services/offline_cache_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DatabaseService().clearAllLocalCaches();
  });

  group('AIO-52: OfflineCacheService persistence, TTL & conflict reconciliation', () {
    test('persists and loads per-user transactions and profiles cleanly', () async {
      final cache = OfflineCacheService();
      final userATx = [
        TransactionRecord(
          id: 'tx-a1',
          userId: 'user-a',
          title: 'Breakfast Cafe',
          amount: 18.50,
          type: TransactionType.expense,
          categoryId: 'food_dining',
          date: DateTime(2026, 5, 10, 9, 0),
        ),
      ];
      final userBTx = [
        TransactionRecord(
          id: 'tx-b1',
          userId: 'user-b',
          title: 'Freelance Payout',
          amount: 950.00,
          type: TransactionType.income,
          categoryId: 'freelance',
          date: DateTime(2026, 5, 11, 14, 0),
        ),
      ];

      await cache.saveTransactions('user-a', userATx);
      await cache.saveTransactions('user-b', userBTx);

      final loadedA = await cache.loadTransactions('user-a');
      final loadedB = await cache.loadTransactions('user-b');
      expect(loadedA, hasLength(1));
      expect(loadedA!.first.title, 'Breakfast Cafe');
      expect(loadedB, hasLength(1));
      expect(loadedB!.first.title, 'Freelance Payout');

      final profile = UserProfile(
        id: 'user-a',
        email: 'a@finwise.test',
        displayName: 'Alice',
        monthlyBudget: 3200.0,
      );
      await cache.saveProfile('user-a', profile);
      final loadedProfile = await cache.loadProfile('user-a');
      expect(loadedProfile, isNotNull);
      expect(loadedProfile!.displayName, 'Alice');
      expect(loadedProfile.monthlyBudget, 3200.0);
    });

    test('evaluates cache TTL freshness accurately', () async {
      final cache = OfflineCacheService();
      final syncedAt = DateTime(2026, 5, 12, 10, 0);
      await cache.saveTransactions('user-ttl', const [], syncedAt: syncedAt);

      expect(
        await cache.isCacheFresh(
          'user-ttl',
          ttl: const Duration(minutes: 30),
          now: DateTime(2026, 5, 12, 10, 20),
        ),
        isTrue,
      );
      expect(
        await cache.isCacheFresh(
          'user-ttl',
          ttl: const Duration(minutes: 30),
          now: DateTime(2026, 5, 12, 10, 45),
        ),
        isFalse,
      );
    });

    test('reconcileTransactions resolves newest-wins and honors pending deletes without duplicates', () {
      final remoteOlder = TransactionRecord(
        id: 'tx-1',
        userId: 'u1',
        title: 'Remote Old Title',
        amount: 20.0,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        date: DateTime(2026, 5, 1),
        updatedAt: DateTime(2026, 5, 1, 10, 0),
      );
      final localNewer = TransactionRecord(
        id: 'tx-1',
        userId: 'u1',
        title: 'Local Edited Title',
        amount: 25.0,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        date: DateTime(2026, 5, 1),
        updatedAt: DateTime(2026, 5, 1, 12, 0),
      );
      final remoteNewer = TransactionRecord(
        id: 'tx-2',
        userId: 'u1',
        title: 'Remote Newer Title',
        amount: 80.0,
        type: TransactionType.expense,
        categoryId: 'shopping',
        date: DateTime(2026, 5, 2),
        updatedAt: DateTime(2026, 5, 2, 15, 0),
      );
      final localOlder = TransactionRecord(
        id: 'tx-2',
        userId: 'u1',
        title: 'Local Stale Title',
        amount: 70.0,
        type: TransactionType.expense,
        categoryId: 'shopping',
        date: DateTime(2026, 5, 2),
        updatedAt: DateTime(2026, 5, 2, 9, 0),
      );
      final pendingDeleted = TransactionRecord(
        id: 'tx-3',
        userId: 'u1',
        title: 'Deleted Offline',
        amount: 12.0,
        type: TransactionType.expense,
        categoryId: 'other',
        date: DateTime(2026, 5, 3),
      );

      final merged = OfflineCacheService.reconcileTransactions(
        remote: [remoteOlder, remoteNewer, pendingDeleted],
        local: [localNewer, localOlder],
        pendingDeletedIds: const {'tx-3'},
      );

      expect(merged.map((e) => e.id).toList(), ['tx-2', 'tx-1']);
      expect(merged.firstWhere((e) => e.id == 'tx-1').title, 'Local Edited Title');
      expect(merged.firstWhere((e) => e.id == 'tx-2').title, 'Remote Newer Title');
    });

    test('coalesces offline create + update and removes create + delete from pending queue', () async {
      final cache = OfflineCacheService();
      await cache.enqueueOperation(
        PendingOfflineOperation(
          id: 'op-1',
          userId: 'u1',
          type: OfflineMutationType.create,
          transactionId: 'tx-local',
          transactionJson: {'id': 'tx-local', 'title': 'Draft'},
        ),
      );
      await cache.enqueueOperation(
        PendingOfflineOperation(
          id: 'op-2',
          userId: 'u1',
          type: OfflineMutationType.update,
          transactionId: 'tx-local',
          transactionJson: {'id': 'tx-local', 'title': 'Updated Draft'},
        ),
      );

      var ops = await cache.loadPendingOperations('u1');
      expect(ops, hasLength(1));
      expect(ops.first.type, OfflineMutationType.create);
      expect(ops.first.transactionJson?['title'], 'Updated Draft');

      await cache.enqueueOperation(
        PendingOfflineOperation(
          id: 'op-3',
          userId: 'u1',
          type: OfflineMutationType.delete,
          transactionId: 'tx-local',
        ),
      );
      ops = await cache.loadPendingOperations('u1');
      expect(ops, isEmpty);
    });

    test('DatabaseService persists offline CRUD across in-memory cache resets and clears on sign-out', () async {
      final db = DatabaseService();
      await db.getTransactions('offline_user_52');
      await db.createTransaction(
        TransactionRecord(
          id: 'offline_tx_52',
          userId: 'offline_user_52',
          title: 'Offline Nasi Lemak',
          amount: 11.50,
          type: TransactionType.expense,
          categoryId: 'food_dining',
          date: DateTime(2026, 5, 14),
        ),
      );

      // Clear in-memory map only via a fresh cache read check
      final cache = OfflineCacheService();
      final cached = await cache.loadTransactions('offline_user_52');
      expect(cached, isNotNull);
      expect(cached!.any((t) => t.id == 'offline_tx_52'), isTrue);
      expect(await db.lastSyncedAt('offline_user_52'), isNotNull);

      await db.deleteUserRecords('offline_user_52');
      expect(await cache.loadTransactions('offline_user_52'), isNull);
    });
  });
}
