import 'package:finwise_app/models/ai_insight_history_entry.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/services/ai_insight_history_service.dart';
import 'package:finwise_app/services/ai_purchase_insights_service.dart';
import 'package:finwise_app/widgets/ai_purchase_insight_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubAiInsightsService extends AiPurchaseInsightsService {
  @override
  Future<AiPurchaseInsightResult> generateInsight(
    List<Map<String, Object>> recentTransactions,
  ) async {
    return const AiPurchaseInsightResult(
      insight: '✨ FinWise noticed: Coffee spend increased this week.',
      engine: 'gemini-insights',
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AiInsightHistoryService', () {
    test('persists, deduplicates consecutive duplicates, and isolates users', () async {
      final service = AiInsightHistoryService();
      final t1 = DateTime(2026, 12, 20, 10, 0);

      await service.addEntry(
        'user-a',
        AiInsightHistoryEntry(
          id: '1',
          insight: 'Insight Alpha',
          engine: 'gemini-insights',
          generatedAt: t1,
        ),
      );
      // Consecutive duplicate should be skipped
      await service.addEntry(
        'user-a',
        AiInsightHistoryEntry(
          id: '2',
          insight: 'Insight Alpha',
          engine: 'gemini-insights',
          generatedAt: t1.add(const Duration(minutes: 1)),
        ),
      );
      await service.addEntry(
        'user-a',
        AiInsightHistoryEntry(
          id: '3',
          insight: 'Insight Beta',
          engine: 'smart-pattern-agent',
          generatedAt: t1.add(const Duration(minutes: 2)),
        ),
      );

      final userAHistory = await service.loadHistory('user-a');
      final userBHistory = await service.loadHistory('user-b');
      expect(userAHistory.length, 2);
      expect(userAHistory.first.insight, 'Insight Beta');
      expect(userBHistory, isEmpty);

      await service.deleteEntry('user-a', '3');
      final afterDelete = await service.loadHistory('user-a');
      expect(afterDelete.length, 1);
      expect(afterDelete.first.id, '1');

      await service.clearHistory('user-a');
      expect(await service.loadHistory('user-a'), isEmpty);
    });

    test('caps saved history at 20 entries', () async {
      final service = AiInsightHistoryService();
      final base = DateTime(2026, 12, 1, 9, 0);

      for (var i = 0; i < 25; i++) {
        await service.addEntry(
          'user-cap',
          AiInsightHistoryEntry(
            id: 'entry-$i',
            insight: 'Unique insight #$i',
            engine: 'gemini-insights',
            generatedAt: base.add(Duration(minutes: i)),
          ),
        );
      }

      final history = await service.loadHistory('user-cap');
      expect(history.length, AiInsightHistoryService.maxEntriesPerUser);
      expect(history.first.insight, 'Unique insight #24');
    });
  });

  group('AiPurchaseInsightCard history UI', () {
    testWidgets('shows history toggle, expands entries, and clears history',
        (tester) async {
      final service = AiInsightHistoryService();
      await service.addEntry(
        '',
        AiInsightHistoryEntry(
          id: 'h-1',
          insight: 'Past insight about weekend dining.',
          engine: 'gemini-insights',
          generatedAt: DateTime(2026, 12, 19, 14, 30),
        ),
      );

      final provider = TransactionProvider(
        aiPurchaseInsightsService: _StubAiInsightsService(),
        aiInsightHistoryService: service,
      );
      await provider.loadAiInsightHistory();

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: AiPurchaseInsightCard(),
              ),
            ),
          ),
        ),
      );

      expect(find.text('History (1)'), findsOneWidget);
      await tester.tap(find.text('History (1)'));
      await tester.pump();

      expect(find.text('Previous Insights History'), findsOneWidget);
      expect(find.text('Past insight about weekend dining.'), findsOneWidget);

      await tester.tap(find.text('Clear History'));
      await tester.pumpAndSettle();

      expect(find.text('Previous Insights History'), findsNothing);
      expect(provider.aiInsightHistory, isEmpty);
      expect(
        provider.transactions,
        isA<List<TransactionRecord>>(),
      );
    });
  });
}
