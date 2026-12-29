import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/smart_ledger_models.dart';
import '../models/transaction_record.dart';

class SmartLedgerProvider extends ChangeNotifier {
  static const String _storagePrefix = 'finwise_smart_ledger_v1_';
  final _uuid = const Uuid();
  final http.Client _client;

  SmartLedgerProvider({http.Client? client})
      : _client = client ?? http.Client();

  String _userId = '';
  bool _disposed = false;
  bool _excludeTripsFromMonthly = true;
  bool _applyReimbursementsToMonthly = true;
  bool _isSyncingEod = false;
  bool _isReconcilingAi = false;
  double _usdToMyrRate = 4.45;
  DateTime? _lastEodSyncAt;
  String? _statusMessage;

  List<SmartTrip> _trips = [];
  List<ReimbursementOffset> _offsets = [];
  List<AccountTransfer> _transfers = [];
  Map<String, double> _openingBalances = {};
  List<InvestmentHolding> _holdings = [];

  List<SmartTrip> get trips => List.unmodifiable(_trips);
  List<ReimbursementOffset> get offsets => List.unmodifiable(_offsets);
  List<AccountTransfer> get transfers => List.unmodifiable(_transfers);
  Map<String, double> get openingBalances => Map.unmodifiable(_openingBalances);
  List<InvestmentHolding> get holdings => List.unmodifiable(_holdings);
  bool get excludeTripsFromMonthly => _excludeTripsFromMonthly;
  bool get applyReimbursementsToMonthly => _applyReimbursementsToMonthly;
  bool get isSyncingEod => _isSyncingEod;
  bool get isReconcilingAi => _isReconcilingAi;
  double get usdToMyrRate => _usdToMyrRate;
  DateTime? get lastEodSyncAt => _lastEodSyncAt;
  String? get statusMessage => _statusMessage;

  static String _keyForUser(String userId) {
    final cleaned = userId.trim().isEmpty ? 'guest' : userId.trim();
    return '$_storagePrefix$cleaned';
  }

  static Uri? _resolveApiUri(String path) {
    const appUrl = String.fromEnvironment('APP_URL');
    if (kIsWeb) {
      return Uri.base.resolve(path);
    }
    if (appUrl.trim().isEmpty) return null;
    final parsed = Uri.tryParse(appUrl);
    if (parsed == null ||
        !parsed.hasAuthority ||
        (parsed.scheme != 'https' && parsed.scheme != 'http')) {
      return null;
    }
    return parsed.resolve(path);
  }

  void loadForUser(String userId) {
    _userId = userId;
    unawaited(_loadFromPrefs(userId));
  }

  Future<void> _loadFromPrefs(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyForUser(userId));
      if (raw == null || raw.isEmpty || _disposed || _userId != userId) return;
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return;

      _trips = (map['trips'] is List)
          ? (map['trips'] as List)
              .whereType<Map>()
              .map((m) => SmartTrip.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : [];
      _offsets = (map['offsets'] is List)
          ? (map['offsets'] as List)
              .whereType<Map>()
              .map((m) =>
                  ReimbursementOffset.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : [];
      _transfers = (map['transfers'] is List)
          ? (map['transfers'] as List)
              .whereType<Map>()
              .map((m) =>
                  AccountTransfer.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : [];
      if (map['openingBalances'] is Map) {
        _openingBalances = (map['openingBalances'] as Map).map(
          (k, v) => MapEntry(k.toString(), (v as num?)?.toDouble() ?? 0.0),
        );
      }
      _holdings = (map['holdings'] is List)
          ? (map['holdings'] as List)
              .whereType<Map>()
              .map((m) =>
                  InvestmentHolding.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : [];
      _usdToMyrRate = (map['usdToMyrRate'] as num?)?.toDouble() ?? 4.45;
      _excludeTripsFromMonthly = map['excludeTripsFromMonthly'] is bool
          ? map['excludeTripsFromMonthly'] as bool
          : true;
      _applyReimbursementsToMonthly = map['applyReimbursementsToMonthly'] is bool
          ? map['applyReimbursementsToMonthly'] as bool
          : true;
      _lastEodSyncAt = map['lastEodSyncAt'] != null
          ? DateTime.tryParse(map['lastEodSyncAt'].toString())
          : null;
      if (!_disposed) notifyListeners();
    } catch (_) {
      // Safe fallback when SharedPreferences is unavailable.
    }
  }

  void _persist() {
    final snapshot = jsonEncode({
      'trips': _trips.map((t) => t.toJson()).toList(),
      'offsets': _offsets.map((o) => o.toJson()).toList(),
      'transfers': _transfers.map((t) => t.toJson()).toList(),
      'openingBalances': _openingBalances,
      'holdings': _holdings.map((h) => h.toJson()).toList(),
      'usdToMyrRate': _usdToMyrRate,
      'excludeTripsFromMonthly': _excludeTripsFromMonthly,
      'applyReimbursementsToMonthly': _applyReimbursementsToMonthly,
      'lastEodSyncAt': _lastEodSyncAt?.toIso8601String(),
    });
    final key = _keyForUser(_userId);
    unawaited(
      SharedPreferences.getInstance()
          .then((prefs) => prefs.setString(key, snapshot))
          .catchError((_) => false),
    );
  }

  void _safeNotify() {
    _persist();
    if (!_disposed) notifyListeners();
  }

  // ---- Toggle global monthly calculation modes ------------------------------
  void setExcludeTripsFromMonthly(bool value) {
    _excludeTripsFromMonthly = value;
    _safeNotify();
  }

  void setApplyReimbursementsToMonthly(bool value) {
    _applyReimbursementsToMonthly = value;
    _safeNotify();
  }

  // ---- Trips CRUD -----------------------------------------------------------
  void addTrip({
    required String name,
    bool excludeFromMonthlyBudget = true,
    List<String> transactionIds = const [],
    String? notes,
  }) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    _trips = [
      SmartTrip(
        id: _uuid.v4(),
        name: clean,
        excludeFromMonthlyBudget: excludeFromMonthlyBudget,
        transactionIds: List<String>.from(transactionIds),
        notes: notes?.trim(),
        createdAt: DateTime.now(),
      ),
      ..._trips,
    ];
    _safeNotify();
  }

  void toggleTripExclude(String tripId) {
    _trips = _trips
        .map((t) => t.id == tripId
            ? t.copyWith(excludeFromMonthlyBudget: !t.excludeFromMonthlyBudget)
            : t)
        .toList();
    _safeNotify();
  }

  void toggleTransactionInTrip(String tripId, String transactionId) {
    _trips = _trips.map((t) {
      if (t.id != tripId) return t;
      final next = List<String>.from(t.transactionIds);
      if (next.contains(transactionId)) {
        next.remove(transactionId);
      } else {
        next.add(transactionId);
      }
      return t.copyWith(transactionIds: next);
    }).toList();
    _safeNotify();
  }

  void deleteTrip(String tripId) {
    _trips = _trips.where((t) => t.id != tripId).toList();
    _safeNotify();
  }

  // ---- Reimbursement Offsets CRUD -------------------------------------------
  void createReimbursementOffset({
    String? transactionId,
    required String transactionTitle,
    required double paidAmount,
    required double expectedRecovery,
  }) {
    if (!paidAmount.isFinite || paidAmount <= 0) return;
    final cleanExpected =
        expectedRecovery.isFinite && expectedRecovery >= 0
            ? expectedRecovery
            : 0.0;
    _offsets = [
      ReimbursementOffset(
        id: _uuid.v4(),
        transactionId: transactionId,
        transactionTitle: transactionTitle.trim().isEmpty
            ? 'Shared Expense'
            : transactionTitle.trim(),
        paidAmount: paidAmount,
        expectedRecovery: cleanExpected,
        createdAt: DateTime.now(),
      ),
      ..._offsets,
    ];
    _safeNotify();
  }

  void addReimbursementPayback({
    required String offsetId,
    required String payerName,
    required double amount,
    required String accountName,
    String? note,
  }) {
    if (!amount.isFinite || amount <= 0) return;
    final entry = ReimbursementEntry(
      id: _uuid.v4(),
      payerName: payerName.trim().isEmpty ? 'Friend' : payerName.trim(),
      amount: amount,
      date: DateTime.now(),
      accountName: accountName.trim().isEmpty ? 'TNG eWallet' : accountName.trim(),
      note: note?.trim(),
    );
    _offsets = _offsets.map((o) {
      if (o.id != offsetId) return o;
      return o.copyWith(entries: [...o.entries, entry]);
    }).toList();
    _safeNotify();
  }

  void deleteReimbursementOffset(String offsetId) {
    _offsets = _offsets.where((o) => o.id != offsetId).toList();
    _safeNotify();
  }

  // ---- Account Transfers & Opening Balances ---------------------------------
  void addAccountTransfer({
    required String fromAccount,
    required String toAccount,
    required double amount,
    DateTime? date,
    String? notes,
  }) {
    final from = fromAccount.trim();
    final to = toAccount.trim();
    if (from.isEmpty || to.isEmpty || from == to) return;
    if (!amount.isFinite || amount <= 0) return;
    _transfers = [
      AccountTransfer(
        id: _uuid.v4(),
        fromAccount: from,
        toAccount: to,
        amount: amount,
        date: date ?? DateTime.now(),
        notes: notes?.trim(),
      ),
      ..._transfers,
    ];
    _safeNotify();
  }

  void deleteAccountTransfer(String transferId) {
    _transfers = _transfers.where((t) => t.id != transferId).toList();
    _safeNotify();
  }

  void setOpeningBalance(String accountName, double balance) {
    final acc = accountName.trim();
    if (acc.isEmpty || !balance.isFinite) return;
    _openingBalances = {..._openingBalances, acc: balance};
    _safeNotify();
  }

  // ---- AI Account Reconciliation --------------------------------------------
  Future<ReconciliationResult> reconcileAccountWithAi({
    required String accountName,
    required double ledgerBalance,
    required double actualBalance,
    required Iterable<TransactionRecord> transactions,
    String currency = 'RM',
  }) async {
    _isReconcilingAi = true;
    if (!_disposed) notifyListeners();

    final fallback = SmartLedgerCalculator.detectReconciliationClues(
      accountName: accountName,
      ledgerBalance: ledgerBalance,
      actualBalance: actualBalance,
      transactions: transactions,
      transfers: _transfers,
      offsets: _offsets,
      currency: currency,
    );

    try {
      final uri = _resolveApiUri('/api/reconcile-ai');
      if (uri == null) return fallback;

      final response = await _client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'accountName': accountName,
              'ledgerBalance': ledgerBalance,
              'actualBalance': actualBalance,
              'currency': currency,
              'recentTransactions': transactions
                  .take(60)
                  .map((t) => {
                        'title': t.title,
                        'amount': t.amount,
                        'date': t.date.toIso8601String().split('T').first,
                        'accountName': t.accountName ?? 'Cash',
                        'type': t.isIncome ? 'income' : 'expense',
                      })
                  .toList(),
              'transfers': _transfers
                  .take(40)
                  .map((tr) => {
                        'fromAccount': tr.fromAccount,
                        'toAccount': tr.toAccount,
                        'amount': tr.amount,
                        'date': tr.date.toIso8601String().split('T').first,
                      })
                  .toList(),
              'pendingReimbursements': _offsets
                  .where((o) => o.pendingRecovery > 0)
                  .take(40)
                  .map((o) => {
                        'title': o.transactionTitle,
                        'pendingAmount': o.pendingRecovery,
                      })
                  .toList(),
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['success'] == true) {
          final rawClues = decoded['clues'] is List
              ? (decoded['clues'] as List)
                  .whereType<Map>()
                  .map((m) => ReconciliationClue.fromJson(
                      Map<String, dynamic>.from(m)))
                  .toList()
              : fallback.clues;
          return ReconciliationResult(
            accountName: accountName,
            ledgerBalance: ledgerBalance,
            actualBalance: actualBalance,
            discrepancy:
                (decoded['discrepancy'] as num?)?.toDouble() ?? fallback.discrepancy,
            matched: decoded['matched'] == true,
            summary: (decoded['summary'] ?? fallback.summary).toString(),
            engine: (decoded['engine'] ?? 'gemini').toString(),
            clues: rawClues,
            disclaimer: (decoded['disclaimer'] ??
                    SmartLedgerCalculator.reconciliationDisclaimer)
                .toString(),
          );
        }
      }
      return fallback;
    } catch (_) {
      return fallback;
    } finally {
      _isReconcilingAi = false;
      if (!_disposed) notifyListeners();
    }
  }

  // ---- Moomoo EOD Investment Portfolio --------------------------------------
  void addOrUpdateHolding({
    String? id,
    required String symbol,
    required String name,
    required double shares,
    required double avgCost,
    String currency = 'USD',
    String broker = 'Moomoo',
  }) {
    final cleanSym = symbol.trim().toUpperCase();
    if (cleanSym.isEmpty || !shares.isFinite || shares < 0 || !avgCost.isFinite || avgCost < 0) {
      return;
    }
    final existingIdx = _holdings.indexWhere((h) =>
        (id != null && h.id == id) || h.symbol.toUpperCase() == cleanSym);
    if (existingIdx >= 0) {
      final updated = List<InvestmentHolding>.from(_holdings);
      updated[existingIdx] = updated[existingIdx].copyWith(
        symbol: cleanSym,
        name: name.trim().isEmpty ? cleanSym : name.trim(),
        shares: shares,
        avgCost: avgCost,
        currency: currency.toUpperCase(),
        broker: broker,
      );
      _holdings = updated;
    } else {
      _holdings = [
        InvestmentHolding(
          id: id ?? _uuid.v4(),
          broker: broker,
          symbol: cleanSym,
          name: name.trim().isEmpty ? cleanSym : name.trim(),
          shares: shares,
          avgCost: avgCost,
          currency: currency.toUpperCase(),
        ),
        ..._holdings,
      ];
    }
    _safeNotify();
  }

  void deleteHolding(String holdingId) {
    _holdings = _holdings.where((h) => h.id != holdingId).toList();
    _safeNotify();
  }

  Future<void> refreshEodPrices({bool force = false}) async {
    if (_holdings.isEmpty) return;
    final now = DateTime.now();
    if (!force &&
        _lastEodSyncAt != null &&
        _lastEodSyncAt!.year == now.year &&
        _lastEodSyncAt!.month == now.month &&
        _lastEodSyncAt!.day == now.day) {
      _statusMessage = 'Already synced today (EOD). Tap Sync to force refresh.';
      if (!_disposed) notifyListeners();
      return;
    }

    final uri = _resolveApiUri('/api/market-eod');
    if (uri == null) {
      _statusMessage =
          'Set APP_URL to sync live EOD close prices. Using average cost.';
      if (!_disposed) notifyListeners();
      return;
    }

    _isSyncingEod = true;
    _statusMessage = null;
    if (!_disposed) notifyListeners();

    try {
      final symbols = _holdings.map((h) => h.symbol.toUpperCase()).toList();
      final response = await _client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'symbols': symbols, 'force': force}),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['success'] == true) {
          final fx = (decoded['fxRates']?['USD_MYR'] as num?)?.toDouble();
          if (fx != null && fx.isFinite && fx > 0) {
            _usdToMyrRate = fx;
          }
          final quoteMap = <String, Map<String, dynamic>>{};
          if (decoded['quotes'] is List) {
            for (final q in decoded['quotes']) {
              if (q is Map && q['ok'] == true && q['symbol'] != null) {
                quoteMap[q['symbol'].toString().toUpperCase()] =
                    Map<String, dynamic>.from(q);
              }
            }
          }
          var updatedCount = 0;
          _holdings = _holdings.map((h) {
            final q = quoteMap[h.symbol.toUpperCase()];
            if (q == null) return h;
            updatedCount++;
            return h.copyWith(
              name: (q['name'] ?? h.name).toString(),
              currency: (q['currency'] ?? h.currency).toString(),
              lastClosePrice: (q['closePrice'] as num?)?.toDouble(),
              previousClosePrice: (q['previousClose'] as num?)?.toDouble(),
              lastSyncedAt: now,
            );
          }).toList();
          _lastEodSyncAt = now;
          _statusMessage = 'Updated $updatedCount/${_holdings.length} EOD close prices.';
          _persist();
        }
      } else {
        _statusMessage = 'Market sync failed (HTTP ${response.statusCode}).';
      }
    } catch (_) {
      _statusMessage = 'Could not reach market EOD service.';
    } finally {
      _isSyncingEod = false;
      if (!_disposed) notifyListeners();
    }
  }

  void clear() {
    _userId = '';
    _trips = [];
    _offsets = [];
    _transfers = [];
    _openingBalances = {};
    _holdings = [];
    _statusMessage = null;
    _lastEodSyncAt = null;
    _isSyncingEod = false;
    _isReconcilingAi = false;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _client.close();
    super.dispose();
  }
}
