import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/recurring_transaction.dart';
import '../models/transaction_record.dart';

/// State manager for per-user recurring transaction rules (AIO-164).
class RecurringTransactionProvider extends ChangeNotifier {
  static const String _storagePrefix = 'finwise_recurring_tx_';

  final _uuid = const Uuid();
  List<RecurringTransaction> _rules = [];
  String _currentUserId = '';
  bool _isLoading = false;

  List<RecurringTransaction> get rules => List.unmodifiable(_rules);
  List<RecurringTransaction> get activeRules =>
      _rules.where((r) => r.isActive).toList();
  bool get isLoading => _isLoading;
  String get currentUserId => _currentUserId;

  List<RecurringTransaction> dueRulesAt([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    return _rules.where((r) => r.isDueAt(now)).toList();
  }

  double get monthlyRecurringEstimate {
    return activeRules
        .where((r) => r.type == TransactionType.expense)
        .fold(0.0, (sum, r) => sum + (r.amount * r.frequency.monthlyMultiplier));
  }

  String _keyForUser(String userId) =>
      '$_storagePrefix${userId.isEmpty ? 'guest_user' : userId}';

  Future<void> loadForUser(String userId) async {
    _currentUserId = userId;
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyForUser(userId));
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _rules = decoded
              .whereType<Map>()
              .map((m) =>
                  RecurringTransaction.fromJson(Map<String, dynamic>.from(m)))
              .where((r) => r.id.isNotEmpty)
              .toList();
        }
      } else {
        _rules = [];
      }
    } catch (e) {
      debugPrint('[RecurringTransactionProvider] loadForUser notice: $e');
      _rules = [];
    } finally {
      _rules.sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _keyForUser(_currentUserId),
        jsonEncode(_rules.map((r) => r.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('[RecurringTransactionProvider] persist notice: $e');
    }
  }

  String? _validateInputs(String title, double amount) {
    if (title.trim().isEmpty) return 'Title cannot be empty.';
    if (amount.isNaN || amount.isInfinite || amount <= 0) {
      return 'Amount must be greater than 0.';
    }
    return null;
  }

  Future<String?> addRule({
    required String title,
    required double amount,
    required TransactionType type,
    required String categoryId,
    required RecurrenceFrequency frequency,
    required DateTime startDate,
    DateTime? endDate,
    String? notes,
  }) async {
    final err = _validateInputs(title, amount);
    if (err != null) return err;

    final sanitizedTitle =
        title.trim().replaceAll('<', '').replaceAll('>', '');
    final rule = RecurringTransaction(
      id: 'rec_${_uuid.v4()}',
      userId: _currentUserId.isEmpty ? 'guest_user' : _currentUserId,
      title: sanitizedTitle,
      amount: amount,
      type: type,
      categoryId: categoryId,
      frequency: frequency,
      startDate: DateTime(startDate.year, startDate.month, startDate.day),
      endDate: endDate == null
          ? null
          : DateTime(endDate.year, endDate.month, endDate.day),
      notes: notes?.trim().replaceAll('<', '').replaceAll('>', ''),
    );
    _rules.add(rule);
    _rules.sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
    await _persist();
    notifyListeners();
    return null;
  }

  Future<String?> updateRule(RecurringTransaction updated) async {
    final err = _validateInputs(updated.title, updated.amount);
    if (err != null) return err;
    final idx = _rules.indexWhere((r) => r.id == updated.id);
    if (idx == -1) return 'Schedule not found.';
    _rules[idx] = updated;
    _rules.sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
    await _persist();
    notifyListeners();
    return null;
  }

  Future<void> toggleActive(String id, bool isActive) async {
    final idx = _rules.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    _rules[idx] = _rules[idx].copyWith(isActive: isActive);
    await _persist();
    notifyListeners();
  }

  Future<void> markLogged(String id, {DateTime? loggedAt}) async {
    final idx = _rules.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final ref = loggedAt ?? DateTime.now();
    _rules[idx] = _rules[idx].copyWith(
      lastLoggedDate: DateTime(ref.year, ref.month, ref.day),
    );
    _rules.sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
    await _persist();
    notifyListeners();
  }

  Future<void> deleteRule(String id) async {
    _rules.removeWhere((r) => r.id == id);
    await _persist();
    notifyListeners();
  }

  void clear() {
    _rules = [];
    _currentUserId = '';
    _isLoading = false;
    notifyListeners();
  }
}
