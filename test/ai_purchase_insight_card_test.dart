import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/services/ai_purchase_insights_service.dart';
import 'package:finwise_app/widgets/ai_purchase_insight_card.dart';

Widget _app(TransactionProvider provider) {
  return ChangeNotifierProvider<TransactionProvider>.value(
    value: provider,
    child: const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: AiPurchaseInsightCard(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('asks for more transactions when fewer than three are available',
      (tester) async {
    final service = AiPurchaseInsightsService(
      client: MockClient((_) async => http.Response('{}', 200)),
      endpoint: Uri.parse('https://finwise.example/api/ai-purchase-insights'),
    );
    final provider = TransactionProvider(aiPurchaseInsightsService: service);
    addTearDown(provider.dispose);
    addTearDown(service.dispose);

    await tester.pumpWidget(_app(provider));

    expect(
      find.textContaining('Log at least 3 expenses from the last 14 days'),
      findsOneWidget,
    );
    expect(find.text('Generate insight'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders generated insights and supports an explicit refresh',
      (tester) async {
    var requestCount = 0;
    final service = AiPurchaseInsightsService(
      client: MockClient((_) async {
        requestCount++;
        return http.Response(
          jsonEncode({
            'success': true,
            'engine': 'gemini-insights',
            'insight': 'FinWise noticed: Plan your cafe visits.',
          }),
          200,
        );
      }),
      endpoint: Uri.parse('https://finwise.example/api/ai-purchase-insights'),
    );
    final provider = TransactionProvider(aiPurchaseInsightsService: service);
    addTearDown(provider.dispose);
    addTearDown(service.dispose);
    final fetchTransactions =
        provider.fetchTransactions('demo-ai-insight-card-test');
    await tester.pump(const Duration(milliseconds: 250));
    await fetchTransactions;

    await tester.pumpWidget(_app(provider));
    expect(find.text('Generate insight'), findsOneWidget);

    await tester.tap(find.text('Generate insight'));
    await provider.generateRecentAiPurchaseInsight();
    await tester.pump();

    expect(find.textContaining('Plan your cafe visits'), findsOneWidget);
    expect(find.text('AI insight'), findsOneWidget);
    expect(find.text('Refresh insight'), findsOneWidget);
    expect(requestCount, 1);

    await tester.tap(find.text('Refresh insight'));
    await provider.generateRecentAiPurchaseInsight(forceRefresh: true);
    await tester.pump();
    expect(requestCount, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows a local fallback when the AI request fails',
      (tester) async {
    final service = AiPurchaseInsightsService(
      client: MockClient((_) async => http.Response('{}', 500)),
      endpoint: Uri.parse('https://finwise.example/api/ai-purchase-insights'),
    );
    final provider = TransactionProvider(aiPurchaseInsightsService: service);
    addTearDown(provider.dispose);
    addTearDown(service.dispose);
    final fetchTransactions =
        provider.fetchTransactions('demo-ai-insight-error-test');
    await tester.pump(const Duration(milliseconds: 250));
    await fetchTransactions;

    await tester.pumpWidget(_app(provider));
    await tester.tap(find.text('Generate insight'));
    await provider.generateRecentAiPurchaseInsight();
    await tester.pump();

    expect(find.textContaining('could not be generated'), findsOneWidget);
    expect(find.text('Local pattern-based fallback'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
