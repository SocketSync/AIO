import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/ai_insight_history_entry.dart';
import '../models/transaction_record.dart';
import '../services/ai_insight_history_service.dart';
import '../services/ai_purchase_insights_service.dart';
import '../services/database_service.dart';

/// Global [ChangeNotifier] state manager for user transactions, filters,
/// balance aggregations, and AI receipt insights (AIO-28).
class TransactionProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final _uuid = const Uuid();
  final AiPurchaseInsightsService _aiPurchaseInsightsService;
  final AiInsightHistoryService _aiInsightHistoryService;
  final bool _ownsAiPurchaseInsightsService;

  TransactionProvider({
    AiPurchaseInsightsService? aiPurchaseInsightsService,
    AiInsightHistoryService? aiInsightHistoryService,
  })  : _aiPurchaseInsightsService =
            aiPurchaseInsightsService ?? AiPurchaseInsightsService(),
        _aiInsightHistoryService =
            aiInsightHistoryService ?? AiInsightHistoryService(),
        _ownsAiPurchaseInsightsService = aiPurchaseInsightsService == null;

  List<TransactionRecord> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _currentUserId = '';
  int _sessionEpoch = 0;
  bool _disposed = false;

  // Filters
  String? _selectedCategory;
  TransactionType? _selectedType;
  DateTime? _selectedMonth;
  String _searchQuery = '';
  String? _lastCreatedTransactionId;
  String? _recentAiPurchaseInsight;
  String? _recentAiPurchaseInsightEngine;
  String? _recentAiPurchaseInsightError;
  String? _recentAiPurchaseInsightCacheKey;
  DateTime? _recentAiPurchaseInsightGeneratedAt;
  bool _isGeneratingRecentAiPurchaseInsight = false;
  Future<void>? _recentAiPurchaseInsightRequest;
  int _recentAiPurchaseInsightEpoch = 0;
  List<AiInsightHistoryEntry> _aiInsightHistory = const [];

  // Getters
  List<TransactionRecord> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get currentUserId => _currentUserId;
  String? get selectedCategory => _selectedCategory;
  TransactionType? get selectedType => _selectedType;
  DateTime? get selectedMonth => _selectedMonth;
  String get searchQuery => _searchQuery;
  String? get lastCreatedTransactionId => _lastCreatedTransactionId;
  String? get recentAiPurchaseInsight => _recentAiPurchaseInsight;
  String? get recentAiPurchaseInsightEngine =>
      _recentAiPurchaseInsightEngine;
  String? get recentAiPurchaseInsightError =>
      _recentAiPurchaseInsightError;
  DateTime? get recentAiPurchaseInsightGeneratedAt =>
      _recentAiPurchaseInsightGeneratedAt;
  bool get isGeneratingRecentAiPurchaseInsight =>
      _isGeneratingRecentAiPurchaseInsight;
  List<AiInsightHistoryEntry> get aiInsightHistory =>
      List.unmodifiable(_aiInsightHistory);
  int get recentExpenseCount =>
      AiPurchaseInsightsService.buildRecentExpensePayload(_transactions).length;

  List<TransactionRecord> get _monthScopedTransactions {
    final month = _selectedMonth;
    if (month == null) return _transactions;
    return _transactions
        .where((t) => t.date.year == month.year && t.date.month == month.month)
        .toList();
  }

  List<TransactionRecord> get filteredTransactions {
    final q = _searchQuery.toLowerCase();
    return _monthScopedTransactions.where((t) {
      final matchesCategory = _selectedCategory == null || t.categoryId == _selectedCategory;
      final matchesType = _selectedType == null || t.type == _selectedType;
      final matchesReceiptItem = q.isNotEmpty &&
          t.receiptItems.any((item) =>
              (item['item_name'] ?? '').toString().toLowerCase().contains(q) ||
              (item['category'] ?? '').toString().toLowerCase().contains(q));
      final matchesQuery = q.isEmpty ||
          t.title.toLowerCase().contains(q) ||
          (t.notes != null && t.notes!.toLowerCase().contains(q)) ||
          matchesReceiptItem;
      return matchesCategory && matchesType && matchesQuery;
    }).toList();
  }

  String _ordinalDay(int day) {
    if (day > 3 && day < 21) return '${day}th';
    switch (day % 10) {
      case 1:
        return '${day}st';
      case 2:
        return '${day}nd';
      case 3:
        return '${day}rd';
      default:
        return '${day}th';
    }
  }

  /// Analyzes the last 14 days of itemized receipt purchases for duplicate/frequent buys.
  String get aiPurchaseInsight {
    final cutoff = DateTime.now().subtract(const Duration(days: 14));
    final recentExpenses = _transactions
        .where((t) => t.isExpense && !t.date.isBefore(cutoff))
        .toList();

    final shoeDates = <DateTime>[];
    final coffeeDates = <DateTime>[];
    double shoeSpend = 0.0;
    double coffeeSpend = 0.0;

    for (final tx in recentExpenses) {
      if (tx.receiptItems.isNotEmpty) {
        for (final item in tx.receiptItems) {
          final name = (item['item_name'] ?? '').toString().toLowerCase();
          final cat = (item['category'] ?? '').toString().toLowerCase();
          final linePrice = ((item['price'] as num?)?.toDouble() ?? 0.0) *
              ((item['quantity'] as num?)?.toInt() ?? 1);
          if (name.contains('shoe') || name.contains('sneaker') || name.contains('footwear')) {
            shoeDates.add(tx.date);
            shoeSpend += linePrice;
          } else if (name.contains('coffee') ||
              name.contains('latte') ||
              name.contains('americano') ||
              cat.contains('coffee')) {
            coffeeDates.add(tx.date);
            coffeeSpend += linePrice;
          }
        }
      } else {
        final lower = tx.title.toLowerCase();
        if (lower.contains('shoe') || lower.contains('sneaker')) {
          shoeDates.add(tx.date);
          shoeSpend += tx.amount;
        } else if (lower.contains('coffee') || lower.contains('cafe')) {
          coffeeDates.add(tx.date);
          coffeeSpend += tx.amount;
        }
      }
    }

    if (shoeDates.length >= 2) {
      shoeDates.sort();
      final d1 = _ordinalDay(shoeDates.first.day);
      final d2 = _ordinalDay(shoeDates.last.day);
      return "✨ FinWise noticed: You bought shoes on the $d1 and the $d2 of this month! Treating yourself is great, but keep an eye on your 'Clothing' budget (RM ${shoeSpend.toStringAsFixed(2)} spent) to avoid overspending this month~";
    }

    if (coffeeDates.length >= 2) {
      return "✨ FinWise noticed: You bought coffee ${coffeeDates.length} times over the last 14 days (RM ${coffeeSpend.toStringAsFixed(2)} total). Brewing at home twice a week could grow your savings!";
    }

    return "✨ FinWise noticed: Your itemized receipt purchases over the last 14 days look well-balanced with no repetitive impulse buys!";
  }

  Future<void> generateRecentAiPurchaseInsight({
    bool forceRefresh = false,
  }) {
    final payload =
        AiPurchaseInsightsService.buildRecentExpensePayload(_transactions);
    if (payload.length < 3) {
      _invalidateRecentAiPurchaseInsight();
      _recentAiPurchaseInsightError = null;
      if (!_disposed) notifyListeners();
      return Future<void>.value();
    }

    final cacheKey = jsonEncode(payload);
    final generatedAt = _recentAiPurchaseInsightGeneratedAt;
    if (!forceRefresh &&
        cacheKey == _recentAiPurchaseInsightCacheKey &&
        generatedAt != null &&
        DateTime.now().difference(generatedAt) <
            AiPurchaseInsightsService.cacheDuration) {
      return Future<void>.value();
    }

    final inFlight = _recentAiPurchaseInsightRequest;
    if (inFlight != null) return inFlight;

    final requestEpoch = _recentAiPurchaseInsightEpoch;
    _isGeneratingRecentAiPurchaseInsight = true;
    _recentAiPurchaseInsightError = null;
    if (!_disposed) notifyListeners();

    late final Future<void> request;
    request = _fetchRecentAiPurchaseInsight(
      payload,
      cacheKey,
      requestEpoch,
    ).whenComplete(() {
      if (identical(_recentAiPurchaseInsightRequest, request)) {
        _recentAiPurchaseInsightRequest = null;
      }
    });
    _recentAiPurchaseInsightRequest = request;
    return request;
  }

  Future<void> _fetchRecentAiPurchaseInsight(
    List<Map<String, Object>> payload,
    String cacheKey,
    int requestEpoch,
  ) async {
    try {
      final result = await _aiPurchaseInsightsService.generateInsight(payload);
      if (requestEpoch != _recentAiPurchaseInsightEpoch || _disposed) return;
      final generatedAt = DateTime.now();
      _recentAiPurchaseInsight = result.insight;
      _recentAiPurchaseInsightEngine = result.engine;
      _recentAiPurchaseInsightCacheKey = cacheKey;
      _recentAiPurchaseInsightGeneratedAt = generatedAt;
      final entry = AiInsightHistoryEntry(
        id: _uuid.v4(),
        insight: result.insight,
        engine: result.engine,
        generatedAt: generatedAt,
      );
      if (_aiInsightHistory.isEmpty ||
          _aiInsightHistory.first.insight.trim() != entry.insight.trim()) {
        _aiInsightHistory = <AiInsightHistoryEntry>[entry, ..._aiInsightHistory]
            .take(AiInsightHistoryService.maxEntriesPerUser)
            .toList();
      }
      unawaited(
        _aiInsightHistoryService
            .addEntry(_currentUserId, entry)
            .then((persisted) {
          if (requestEpoch == _recentAiPurchaseInsightEpoch && !_disposed) {
            _aiInsightHistory = persisted;
            notifyListeners();
          }
        }).catchError((_) {}),
      );
    } on AiPurchaseInsightsException catch (error) {
      if (requestEpoch != _recentAiPurchaseInsightEpoch || _disposed) return;
      _recentAiPurchaseInsightError = error.userMessage;
    } catch (error) {
      if (requestEpoch != _recentAiPurchaseInsightEpoch || _disposed) return;
      debugPrint('Unexpected purchase insight error: $error');
      _recentAiPurchaseInsightError =
          'AI insights are unavailable right now. Please try again.';
    } finally {
      if (requestEpoch == _recentAiPurchaseInsightEpoch && !_disposed) {
        _isGeneratingRecentAiPurchaseInsight = false;
        notifyListeners();
      }
    }
  }

  void _invalidateRecentAiPurchaseInsight() {
    _recentAiPurchaseInsightEpoch++;
    _recentAiPurchaseInsightRequest = null;
    _recentAiPurchaseInsight = null;
    _recentAiPurchaseInsightEngine = null;
    _recentAiPurchaseInsightError = null;
    _recentAiPurchaseInsightCacheKey = null;
    _recentAiPurchaseInsightGeneratedAt = null;
    _isGeneratingRecentAiPurchaseInsight = false;
  }

  List<TransactionRecord> get recentTransactions {
    final sorted = List<TransactionRecord>.from(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  /// AIO-106 / AIO-100: Computes total cash-flow inflow for the active month scope (or all time).
  double get totalIncome {
    return _monthScopedTransactions
        .where((t) => t.isLiquidLedgerTransaction && t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// AIO-106 / AIO-100: Computes total liquid cash-flow outflow for the active month scope (or all time).
  double get totalExpense {
    return _monthScopedTransactions
        .where((t) => t.isLiquidLedgerTransaction && t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// AIO-106 / AIO-100: Computes net liquid cash-flow balance (totalIncome minus totalExpense).
  double get totalBalance => totalIncome - totalExpense;

  double get allTimeBalance {
    final inc = _transactions
        .where((t) => t.isLiquidLedgerTransaction && t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    final exp = _transactions
        .where((t) => t.isLiquidLedgerTransaction && t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    return inc - exp;
  }

  Map<String, double> get categoryExpenses {
    final map = <String, double>{};
    for (var t in _monthScopedTransactions
        .where((t) => t.isLiquidLedgerTransaction && t.type == TransactionType.expense)) {
      map[t.categoryId] = (map[t.categoryId] ?? 0.0) + t.amount;
    }
    return map;
  }

  Future<void> loadAiInsightHistory() async {
    final loaded = await _aiInsightHistoryService.loadHistory(_currentUserId);
    if (_disposed) return;
    _aiInsightHistory = loaded;
    notifyListeners();
  }

  Future<void> deleteAiInsightHistoryEntry(String id) async {
    final updated =
        await _aiInsightHistoryService.deleteEntry(_currentUserId, id);
    if (_disposed) return;
    _aiInsightHistory = updated;
    notifyListeners();
  }

  Future<void> clearAiInsightHistory() async {
    await _aiInsightHistoryService.clearHistory(_currentUserId);
    if (_disposed) return;
    _aiInsightHistory = const [];
    notifyListeners();
  }

  // Load transactions for user
  Future<void> fetchTransactions(String userId) async {
    final int epoch = ++_sessionEpoch;
    _currentUserId = userId;
    _isLoading = true;
    _errorMessage = null;
    if (!_disposed) {
      notifyListeners();
    }

    try {
      final fetched = await _databaseService.getTransactions(userId);
      if (epoch != _sessionEpoch || _disposed) return;
      _transactions = fetched;
      _invalidateRecentAiPurchaseInsight();
      unawaited(
        _aiInsightHistoryService.loadHistory(userId).then((history) {
          if (epoch == _sessionEpoch && !_disposed) {
            _aiInsightHistory = history;
            notifyListeners();
          }
        }).catchError((_) {}),
      );
    } catch (e) {
      if (epoch != _sessionEpoch || _disposed) return;
      _errorMessage = 'Failed to load transactions: $e';
    } finally {
      if (epoch == _sessionEpoch && !_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // CREATE: Add transaction
  Future<bool> addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String categoryId,
    String? accountType,
    String? accountName,
    required DateTime date,
    String? notes,
    List<Map<String, dynamic>> receiptItems = const [],
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newRecord = TransactionRecord(
        id: _uuid.v4(),
        userId: _currentUserId.isEmpty ? 'guest_user' : _currentUserId,
        title: title,
        amount: amount,
        type: type,
        categoryId: categoryId,
        accountType: accountType,
        accountName: accountName,
        date: date,
        notes: notes,
        receiptItems: receiptItems,
      );

      final created = await _databaseService.createTransaction(newRecord);
      _lastCreatedTransactionId = created.id;
      _transactions.insert(0, created);
      _transactions.sort((a, b) => b.date.compareTo(a.date));
      _invalidateRecentAiPurchaseInsight();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add transaction: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // UPDATE: Update transaction
  Future<bool> updateTransaction(TransactionRecord updatedRecord) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _databaseService.updateTransaction(updatedRecord);
      final index = _transactions.indexWhere((t) => t.id == updated.id);
      if (index != -1) {
        _transactions[index] = updated;
        _transactions.sort((a, b) => b.date.compareTo(a.date));
        _invalidateRecentAiPurchaseInsight();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update transaction: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // DELETE: Delete transaction
  Future<bool> deleteTransaction(String transactionId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _databaseService.deleteTransaction(
        transactionId,
        _currentUserId.isEmpty ? 'guest_user' : _currentUserId,
      );
      if (success) {
        _transactions.removeWhere((t) => t.id == transactionId);
        _invalidateRecentAiPurchaseInsight();
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = 'Failed to delete transaction: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Set filter options
  void setCategoryFilter(String? categoryId) {
    _selectedCategory = categoryId;
    notifyListeners();
  }

  void setTypeFilter(TransactionType? type) {
    _selectedType = type;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setMonthFilter(DateTime? month) {
    _selectedMonth = month == null ? null : DateTime(month.year, month.month, 1);
    notifyListeners();
  }

  void previousMonth() {
    final base = _selectedMonth ?? DateTime.now();
    _selectedMonth = DateTime(base.year, base.month - 1, 1);
    notifyListeners();
  }

  void nextMonth() {
    final base = _selectedMonth ?? DateTime.now();
    _selectedMonth = DateTime(base.year, base.month + 1, 1);
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = null;
    _selectedType = null;
    _selectedMonth = null;
    _searchQuery = '';
    notifyListeners();
  }

  /// Clear cached transactions, filters, and active user scope on sign-out.
  void clear() {
    _sessionEpoch++;
    _invalidateRecentAiPurchaseInsight();
    _aiInsightHistory = const [];
    _transactions = [];
    _isLoading = false;
    _errorMessage = null;
    _currentUserId = '';
    _selectedCategory = null;
    _selectedType = null;
    _selectedMonth = null;
    _searchQuery = '';
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Replaces in-memory transactions with a fresh sample dataset in Demo Mode.
  void replaceTransactionsForDemo(
    List<TransactionRecord> sampleTransactions, {
    String userId = 'demo_user',
  }) {
    _sessionEpoch++;
    _currentUserId = userId;
    _transactions = List<TransactionRecord>.from(sampleTransactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    _selectedCategory = null;
    _selectedType = null;
    _selectedMonth = null;
    _searchQuery = '';
    _isLoading = false;
    _errorMessage = null;
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Reassigns all transactions matching [oldCategoryId] to [fallbackCategoryId]
  /// (e.g. `other` or `other_income`) when a user deletes a custom category.
  Future<void> reassignCategory(
    String oldCategoryId,
    String fallbackCategoryId,
  ) async {
    if (oldCategoryId.isEmpty || oldCategoryId == fallbackCategoryId) return;
    final affected = <TransactionRecord>[];
    _transactions = _transactions.map((tx) {
      if (tx.categoryId != oldCategoryId) return tx;
      final updated = TransactionRecord(
        id: tx.id,
        userId: tx.userId,
        title: tx.title,
        amount: tx.amount,
        type: tx.type,
        categoryId: fallbackCategoryId,
        accountType: tx.accountType,
        accountName: tx.accountName,
        date: tx.date,
        notes: tx.notes,
        receiptItems: tx.receiptItems,
        createdAt: tx.createdAt,
        updatedAt: DateTime.now(),
      );
      affected.add(updated);
      return updated;
    }).toList();

    if (_selectedCategory == oldCategoryId) {
      _selectedCategory = null;
    }

    if (!_disposed) {
      notifyListeners();
    }

    for (final updated in affected) {
      try {
        await _databaseService.updateTransaction(updated);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _disposed = true;
    if (_ownsAiPurchaseInsightsService) {
      _aiPurchaseInsightsService.dispose();
    }
    super.dispose();
  }
}


// AIO-98: Transaction type filters.
// AIO-133: Demo seed transactions.
