import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/services/database_service.dart';
import 'package:finwise_app/services/session_scrubber_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AIO-94: clears local storage and in-memory caches when Supabase sign out fails', () async {
    SharedPreferences.setMockInitialValues({
      'profile_theme_preference': 'dark',
      'profile_currency_preference': 'USD',
      'profile_ai_insights': false,
      'unrelated_cached_data': 'private',
    });

    final db = DatabaseService();
    const userId = 'scrub_test_user';
    await db.createTransaction(
      TransactionRecord(
        id: 'scrub_tx_1',
        userId: userId,
        title: 'Sensitive Record',
        amount: 42.0,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        date: DateTime.now(),
      ),
    );

    var resetInMemoryStateCalled = false;
    final scrubber = SessionScrubberService(
      databaseService: db,
      resetInMemoryState: () => resetInMemoryStateCalled = true,
    );

    await scrubber.scrubSession(
      signOut: () async => throw StateError('offline'),
    );

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), isEmpty);
    expect(resetInMemoryStateCalled, isTrue);

    // Non-demo user cache should be completely wiped from memory
    final remainingAfterScrub = await db.getTransactions(userId);
    expect(remainingAfterScrub, isEmpty);
  });
}
