import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/services/ai_purchase_insights_service.dart';

TransactionRecord _transaction({
  required String id,
  required TransactionType type,
  required DateTime date,
  String categoryId = 'food_dining',
  double amount = 12.5,
}) {
  return TransactionRecord(
    id: id,
    userId: 'private-user-id',
    title: 'Cafe Example',
    amount: amount,
    type: type,
    categoryId: categoryId,
    date: date,
    receiptItems: const [
      {'item_name': 'private receipt detail', 'price': 12.5},
    ],
  );
}

List<Map<String, Object>> _samplePayload() => [
      {
        'amount': 12.5,
        'category': 'Food & Dining',
        'merchant': 'Cafe Example',
        'date': '2026-12-14T12:00:00',
      },
      {
        'amount': 8.0,
        'category': 'Food & Dining',
        'merchant': 'Cafe Example',
        'date': '2026-12-13T12:00:00',
      },
      {
        'amount': 20.0,
        'category': 'Shopping',
        'merchant': 'Book Shop',
        'date': '2026-12-12T12:00:00',
      },
    ];

void main() {
  group('AiPurchaseInsightsService', () {
    test('prepares only recent expense fields without user or receipt data',
        () {
      final now = DateTime(2026, 12, 14, 12);
      final payload = AiPurchaseInsightsService.buildRecentExpensePayload(
        [
          _transaction(
            id: 'recent-1',
            type: TransactionType.expense,
            date: now,
          ),
          _transaction(
            id: 'recent-2',
            type: TransactionType.expense,
            date: now.subtract(const Duration(days: 3)),
          ),
          _transaction(
            id: 'boundary',
            type: TransactionType.expense,
            date: now.subtract(const Duration(days: 14)),
          ),
          _transaction(
            id: 'old',
            type: TransactionType.expense,
            date: now.subtract(const Duration(days: 14, seconds: 1)),
          ),
          _transaction(
            id: 'future',
            type: TransactionType.expense,
            date: now.add(const Duration(seconds: 1)),
          ),
          _transaction(
            id: 'income',
            type: TransactionType.income,
            date: now,
          ),
        ],
        now: now,
      );

      expect(payload, hasLength(3));
      expect(payload.first.keys.toSet(), {
        'amount',
        'category',
        'merchant',
        'date',
      });
      expect(payload.first['merchant'], 'Cafe Example');
      expect(payload.first['category'], 'Food & Dining');
      expect(jsonEncode(payload), isNot(contains('private-user-id')));
      expect(jsonEncode(payload), isNot(contains('private receipt detail')));
    });

    test('posts compact transactions and parses the server insight', () async {
      late http.Request capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'success': true,
              'engine': 'gemini-insights',
              'insight': '✨ FinWise noticed: Try grouping your cafe visits.',
            }),
          ),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final service = AiPurchaseInsightsService(
        client: client,
        endpoint: Uri.parse('https://finwise.example/api/ai-purchase-insights'),
      );
      addTearDown(service.dispose);

      final result = await service.generateInsight(_samplePayload());

      expect(capturedRequest.url.path, '/api/ai-purchase-insights');
      expect(
          jsonDecode(capturedRequest.body)['recentTransactions'], hasLength(3));
      expect(result.engine, 'gemini-insights');
      expect(result.insight, contains('grouping your cafe visits'));
      expect(result.isFallback, isFalse);
    });

    test('surfaces rate limits and request timeouts', () async {
      final rateLimitedService = AiPurchaseInsightsService(
        client: MockClient((_) async => http.Response('{}', 429)),
        endpoint: Uri.parse('https://finwise.example/api/ai-purchase-insights'),
      );
      addTearDown(rateLimitedService.dispose);

      await expectLater(
        rateLimitedService.generateInsight(_samplePayload()),
        throwsA(
          isA<AiPurchaseInsightsException>().having(
            (error) => error.userMessage,
            'userMessage',
            contains('busy right now'),
          ),
        ),
      );

      final timeoutService = AiPurchaseInsightsService(
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return http.Response('{}', 200);
        }),
        endpoint: Uri.parse('https://finwise.example/api/ai-purchase-insights'),
        requestTimeout: const Duration(milliseconds: 1),
      );
      addTearDown(timeoutService.dispose);

      await expectLater(
        timeoutService.generateInsight(_samplePayload()),
        throwsA(
          isA<AiPurchaseInsightsException>().having(
            (error) => error.userMessage,
            'userMessage',
            contains('too long'),
          ),
        ),
      );
    });

    test('caches generated insights until explicitly refreshed', () async {
      var requestCount = 0;
      final client = MockClient((_) async {
        requestCount++;
        return http.Response(
          jsonEncode({
            'success': true,
            'engine': 'gemini-insights',
            'insight': 'FinWise noticed: Plan your cafe visits.',
          }),
          200,
        );
      });
      final service = AiPurchaseInsightsService(
        client: client,
        endpoint: Uri.parse('https://finwise.example/api/ai-purchase-insights'),
      );
      final provider = TransactionProvider(aiPurchaseInsightsService: service);
      addTearDown(provider.dispose);
      addTearDown(service.dispose);

      await provider.fetchTransactions('demo-ai-insights-cache-test');
      expect(provider.recentExpenseCount, greaterThanOrEqualTo(3));

      await provider.generateRecentAiPurchaseInsight();
      expect(requestCount, 1);
      expect(provider.recentAiPurchaseInsightGeneratedAt, isNotNull);

      await provider.generateRecentAiPurchaseInsight();
      expect(requestCount, 1);

      await provider.generateRecentAiPurchaseInsight(forceRefresh: true);
      expect(requestCount, 2);
    });
  });
}
