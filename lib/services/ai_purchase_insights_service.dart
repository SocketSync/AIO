import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../utils/ai_response_safety_reviewer.dart';
import 'supabase_service.dart';

class AiPurchaseInsightResult {
  final String insight;
  final String engine;
  final AiSafetyReviewResult? safetyReview;

  const AiPurchaseInsightResult({
    required this.insight,
    required this.engine,
    this.safetyReview,
  });

  bool get isFallback => engine == 'smart-pattern-agent';
}

class AiPurchaseInsightsException implements Exception {
  final String userMessage;

  const AiPurchaseInsightsException(this.userMessage);

  @override
  String toString() => userMessage;
}

class AiPurchaseInsightsService {
  static const Duration requestTimeout = Duration(seconds: 35);
  static const Duration cacheDuration = Duration(minutes: 15);

  final http.Client _client;
  final Uri? _endpoint;
  final Duration _requestTimeout;

  AiPurchaseInsightsService({
    http.Client? client,
    Uri? endpoint,
    Duration requestTimeout = AiPurchaseInsightsService.requestTimeout,
  })  : _client = client ?? http.Client(),
        _endpoint = endpoint ?? _configuredEndpoint,
        _requestTimeout = requestTimeout;

  static Uri? get _configuredEndpoint {
    const appUrl = String.fromEnvironment('APP_URL');
    if (kIsWeb) {
      return Uri.base.resolve('/api/ai-purchase-insights');
    }
    if (appUrl.trim().isEmpty) return null;
    final parsed = Uri.tryParse(appUrl);
    if (parsed == null ||
        !parsed.hasAuthority ||
        (parsed.scheme != 'https' && parsed.scheme != 'http')) {
      return null;
    }
    return parsed.resolve('/api/ai-purchase-insights');
  }

  static List<Map<String, Object>> buildRecentExpensePayload(
    Iterable<TransactionRecord> transactions, {
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    final cutoff = currentTime.subtract(const Duration(days: 14));
    final recentExpenses = transactions
        .where(
          (transaction) =>
              transaction.isExpense &&
              transaction.amount.isFinite &&
              transaction.amount > 0 &&
              !transaction.date.isBefore(cutoff) &&
              !transaction.date.isAfter(currentTime),
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return recentExpenses.take(15).map((transaction) {
      final category = CategoryItem.getById(transaction.categoryId).name;
      final merchant = transaction.title.trim();
      return <String, Object>{
        'amount': double.parse(transaction.amount.toStringAsFixed(2)),
        'category': category.length > 32 ? category.substring(0, 32) : category,
        'merchant': merchant.length > 60 ? merchant.substring(0, 60) : merchant,
        'date': transaction.date.toIso8601String(),
      };
    }).toList();
  }

  Future<AiPurchaseInsightResult> generateInsight(
    List<Map<String, Object>> recentTransactions,
  ) async {
    if (recentTransactions.length < 3) {
      throw const AiPurchaseInsightsException(
        'Log at least 3 recent expenses before generating an insight.',
      );
    }

    final endpoint = _endpoint;
    if (endpoint == null) {
      throw const AiPurchaseInsightsException(
        'AI insights are not configured for this installation.',
      );
    }

    try {
      final response = await _client
          .post(
            endpoint,
            headers: SupabaseService.authHeaders(),
            body: jsonEncode({
              'recentTransactions': recentTransactions,
              'currency': 'RM',
            }),
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 429) {
        throw const AiPurchaseInsightsException(
          'AI insights are busy right now. Please try again shortly.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const AiPurchaseInsightsException(
          'AI insights could not be generated. Please try again.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
        throw const AiPurchaseInsightsException(
          'AI insights returned an invalid response. Please try again.',
        );
      }

      final insight = (decoded['insight'] ?? '').toString().trim();
      if (insight.isEmpty) {
        throw const AiPurchaseInsightsException(
          'AI insights returned an empty response. Please try again.',
        );
      }

      final safetyReview = AiResponseSafetyReviewer.review(insight);
      return AiPurchaseInsightResult(
        insight: safetyReview.reviewedText,
        engine: (decoded['engine'] ?? 'unknown').toString(),
        safetyReview: safetyReview,
      );
    } on AiPurchaseInsightsException {
      rethrow;
    } on TimeoutException {
      throw const AiPurchaseInsightsException(
        'AI insights took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const AiPurchaseInsightsException(
        'Could not connect to AI insights. Check your connection and try again.',
      );
    } on FormatException {
      throw const AiPurchaseInsightsException(
        'AI insights returned an invalid response. Please try again.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
