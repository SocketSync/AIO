import 'dart:convert';

import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/services/ai_purchase_insights_service.dart';
import 'package:finwise_app/services/database_service.dart';
import 'package:finwise_app/widgets/ai_purchase_insight_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

void main() {
  setUp(() {
    DatabaseService().clearAllLocalCaches();
  });

  group('AIO-213: Offline-to-online recovery tests', () {
    test('DatabaseService and TransactionProvider sustain CRUD offline and scrub on sign-out', () async {
      final provider = TransactionProvider();
      addTearDown(provider.dispose);

      await provider.fetchTransactions('demo_offline_recovery');
      expect(provider.transactions, isNotEmpty);

      final initialCount = provider.transactions.length;
      final added = await provider.addTransaction(
        title: 'Offline Kopi',
        amount: 6.50,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        date: DateTime.now(),
      );
      expect(added, isTrue);
      expect(provider.transactions.length, initialCount + 1);

      provider.clear();
      expect(provider.transactions, isEmpty);
      expect(provider.currentUserId, isEmpty);
    });

    testWidgets('AiPurchaseInsightCard fails gracefully offline and recovers cleanly once back online',
        (WidgetTester tester) async {
      bool isOnline = false;
      final mockClient = MockClient((request) async {
        if (!isOnline) {
          throw http.ClientException('SocketException: Network is unreachable');
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'engine': 'gemini-2.5-flash',
            'insight': 'Online recovery succeeded: Dining spend dipped 12% this week.',
          }),
          200,
        );
      });

      final service = AiPurchaseInsightsService(
        client: mockClient,
        endpoint: Uri.parse('https://finwise.test/api/ai-purchase-insights'),
      );
      final provider = TransactionProvider(aiPurchaseInsightsService: service);
      addTearDown(() {
        provider.dispose();
        service.dispose();
      });

      final now = DateTime.now();
      await tester.runAsync(() async {
        await provider.addTransaction(
          title: 'Cafe A',
          amount: 14.0,
          type: TransactionType.expense,
          categoryId: 'food_dining',
          date: now.subtract(const Duration(days: 1)),
        );
        await provider.addTransaction(
          title: 'Grocer B',
          amount: 42.0,
          type: TransactionType.expense,
          categoryId: 'groceries',
          date: now.subtract(const Duration(days: 2)),
        );
        await provider.addTransaction(
          title: 'Transit C',
          amount: 10.0,
          type: TransactionType.expense,
          categoryId: 'transportation',
          date: now.subtract(const Duration(days: 3)),
        );
      });

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: Scaffold(body: AiPurchaseInsightCard()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Offline attempt -> surfaces error + local pattern-based fallback
      await tester.tap(find.text('Generate insight'));
      await tester.pumpAndSettle();

      expect(
        find.text('Could not connect to AI insights. Check your connection and try again.'),
        findsOneWidget,
      );
      expect(find.text('Local pattern-based fallback'), findsOneWidget);

      // Network recovers -> retry generates live AI insight and clears error
      isOnline = true;
      await tester.tap(find.text('Generate insight'));
      await tester.pumpAndSettle();

      expect(
        find.text('Online recovery succeeded: Dining spend dipped 12% this week.'),
        findsOneWidget,
      );
      expect(
        find.text('Could not connect to AI insights. Check your connection and try again.'),
        findsNothing,
      );
      expect(find.text('Refresh insight'), findsOneWidget);
    });

    test('TransactionProvider clear() discards stale error and cached insight across sessions', () async {
      final mockClient = MockClient(
        (_) async => throw http.ClientException('Offline'),
      );
      final service = AiPurchaseInsightsService(
        client: mockClient,
        endpoint: Uri.parse('https://finwise.test/api/ai-purchase-insights'),
      );
      final provider = TransactionProvider(aiPurchaseInsightsService: service);
      addTearDown(() {
        provider.dispose();
        service.dispose();
      });

      final now = DateTime.now();
      for (int i = 0; i < 3; i++) {
        await provider.addTransaction(
          title: 'Offline Item $i',
          amount: 20.0,
          type: TransactionType.expense,
          categoryId: 'food_dining',
          date: now.subtract(Duration(days: i + 1)),
        );
      }

      await provider.generateRecentAiPurchaseInsight();
      expect(provider.recentAiPurchaseInsightError, isNotNull);

      provider.clear();
      expect(provider.recentAiPurchaseInsightError, isNull);
      expect(provider.recentAiPurchaseInsight, isNull);
      expect(provider.transactions, isEmpty);
    });
  });
}
