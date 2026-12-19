import 'dart:async';
import 'dart:convert';

import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/receipt_scanner_screen.dart';
import 'package:finwise_app/services/ai_purchase_insights_service.dart';
import 'package:finwise_app/widgets/ai_purchase_insight_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

Future<void> _seedThreeRecentExpenses(TransactionProvider provider) async {
  final now = DateTime.now();
  for (int i = 0; i < 3; i++) {
    await provider.addTransaction(
      title: 'Slow Net Item $i',
      amount: 15.0 + i,
      type: TransactionType.expense,
      categoryId: 'food_dining',
      date: now.subtract(Duration(days: i + 1)),
    );
  }
}

void main() {
  group('AIO-214: Slow network scenarios', () {
    test('AiPurchaseInsightsService surfaces friendly timeout message when request exceeds deadline',
        () async {
      final client = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 120));
        return http.Response('{"success":true,"insight":"late"}', 200);
      });
      final service = AiPurchaseInsightsService(
        client: client,
        endpoint: Uri.parse('https://finwise.test/api/ai-purchase-insights'),
        requestTimeout: const Duration(milliseconds: 25),
      );
      addTearDown(service.dispose);

      expect(
        () => service.generateInsight(const [
          {'amount': 10.0, 'category': 'Food', 'merchant': 'A', 'date': '2026-06-01T10:00:00'},
          {'amount': 20.0, 'category': 'Food', 'merchant': 'B', 'date': '2026-06-02T10:00:00'},
          {'amount': 30.0, 'category': 'Food', 'merchant': 'C', 'date': '2026-06-03T10:00:00'},
        ]),
        throwsA(
          isA<AiPurchaseInsightsException>().having(
            (e) => e.userMessage,
            'userMessage',
            'AI insights took too long to respond. Please try again.',
          ),
        ),
      );
    });

    test('concurrent slow requests deduplicate to a single HTTP call and stale epoch responses are discarded',
        () async {
      int httpCalls = 0;
      final completer = Completer<http.Response>();
      final client = MockClient((_) {
        httpCalls++;
        return completer.future;
      });
      final service = AiPurchaseInsightsService(
        client: client,
        endpoint: Uri.parse('https://finwise.test/api/ai-purchase-insights'),
      );
      final provider = TransactionProvider(aiPurchaseInsightsService: service);
      addTearDown(() {
        provider.dispose();
        service.dispose();
      });

      await _seedThreeRecentExpenses(provider);

      // Fire two concurrent insight requests while network is slow
      final f1 = provider.generateRecentAiPurchaseInsight();
      final f2 = provider.generateRecentAiPurchaseInsight();
      await Future<void>.delayed(Duration.zero);
      expect(httpCalls, 1);

      // Clear session before slow response arrives (epoch guard)
      provider.clear();
      completer.complete(
        http.Response(
          jsonEncode({
            'success': true,
            'engine': 'gemini-2.5-flash',
            'insight': 'Stale response that must be ignored',
          }),
          200,
        ),
      );
      await Future.wait([f1, f2]);

      expect(provider.recentAiPurchaseInsight, isNull);
      expect(provider.isGeneratingRecentAiPurchaseInsight, isFalse);
    });

    testWidgets('AiPurchaseInsightCard shows loading indicator while slow request is pending and resolves cleanly',
        (WidgetTester tester) async {
      final completer = Completer<http.Response>();
      final client = MockClient((_) => completer.future);
      final service = AiPurchaseInsightsService(
        client: client,
        endpoint: Uri.parse('https://finwise.test/api/ai-purchase-insights'),
      );
      final provider = TransactionProvider(aiPurchaseInsightsService: service);
      addTearDown(() {
        provider.dispose();
        service.dispose();
      });

      await tester.runAsync(() => _seedThreeRecentExpenses(provider));

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: Scaffold(body: AiPurchaseInsightCard()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Generate insight'));
      await tester.pump();

      expect(
        find.text('Reviewing your recent purchase patterns...'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(
        http.Response(
          jsonEncode({
            'success': true,
            'engine': 'gemini-2.5-flash',
            'insight': 'Slow request eventually succeeded cleanly.',
          }),
          200,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Slow request eventually succeeded cleanly.'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('ReceiptScannerScreen Cancel Scan prevents delayed transition to preview',
        (WidgetTester tester) async {
      final txProvider = TransactionProvider();
      addTearDown(txProvider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: txProvider,
          child: const MaterialApp(home: ReceiptScannerScreen()),
        ),
      );

      await tester.tap(find.text('Try Sample Receipt Extraction'));
      await tester.pump();
      expect(find.text('Extracting merchant & line items...'), findsOneWidget);

      await tester.tap(find.text('Cancel Scan'));
      await tester.pump();
      expect(find.text('Ready to scan Receipt'), findsOneWidget);

      // Advance past the 350ms scan timer and verify it never jumps to preview
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Ready to scan Receipt'), findsOneWidget);
      expect(find.text('Review & Edit Extracted Details'), findsNothing);
    });
  });
}
