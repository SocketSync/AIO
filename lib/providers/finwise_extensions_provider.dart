import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/finwise_extensions_models.dart';
import '../models/transaction_record.dart';
import '../services/supabase_service.dart';
import '../utils/math_expression_parser.dart';

/// Shared state manager syncing Trip Groups, Split/Payback Offsets, and
/// Investing (Moomoo) holdings with the exact same Supabase tables as Web.
class FinWiseExtensionsProvider extends ChangeNotifier {
  static const String _configuredApiBase =
      String.fromEnvironment('FINWISE_API_BASE_URL');
  static const String _defaultApiBase = 'http://localhost:3456';
  static const double _defaultUsdMyr = 4.45;
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  final _uuid = const Uuid();
  String _userId = '';
  bool _isSyncingQuotes = false;
  bool _disposed = false;

  List<TripGroup> _trips = [];
  Map<String, String> _txTripLinks = {};
  Map<String, SplitOffsetRecord> _splitOffsets = {};
  List<InvestmentHolding> _holdings = [];
  double _usdMyr = _defaultUsdMyr;
  String? _lastSyncedSlot;
  String _quoteSource = 'yahoo_eod';

  List<TripGroup> get trips => List.unmodifiable(_trips);
  List<InvestmentHolding> get holdings => List.unmodifiable(_holdings);
  double get usdMyr => _usdMyr;
  String? get lastSyncedSlot => _lastSyncedSlot;
  String get quoteSource => _quoteSource;
  bool get isSyncingQuotes => _isSyncingQuotes;

  String get _apiBase {
    final configured = _configuredApiBase.trim();
    if (configured.isNotEmpty) {
      return configured.replaceAll(RegExp(r'/+$'), '');
    }
    return _defaultApiBase;
  }

  String _storageKey(String uid) =>
      'finwise_ext_v1_${uid.isEmpty ? 'guest' : uid.toLowerCase()}';

  bool _isValidUuid(String id) => _uuidRegex.hasMatch(id);

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  void _persistLocalAsync() {
    if (_userId.isEmpty) return;
    final uid = _userId;
    final snapshot = jsonEncode({
      'trips': _trips.map((t) => t.toJson()).toList(),
      'txTripLinks': _txTripLinks,
      'splitOffsets':
          _splitOffsets.map((k, v) => MapEntry(k, v.toJson())),
      'holdings': _holdings.map((h) => h.toJson()).toList(),
      'usdMyr': _usdMyr,
      'lastSyncedSlot': _lastSyncedSlot,
      'quoteSource': _quoteSource,
    });
    unawaited(
      SharedPreferences.getInstance().then((prefs) {
        return prefs.setString(_storageKey(uid), snapshot);
      }).catchError((_) => false),
    );
  }

  Future<void> _restoreLocal(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey(uid));
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw);
      if (map is! Map) return;
      if (map['trips'] is List) {
        _trips = (map['trips'] as List)
            .whereType<Map>()
            .map((m) => TripGroup.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }
      if (map['txTripLinks'] is Map) {
        _txTripLinks = (map['txTripLinks'] as Map)
            .map((k, v) => MapEntry(k.toString(), v.toString()));
      }
      if (map['splitOffsets'] is Map) {
        _splitOffsets = (map['splitOffsets'] as Map).map(
          (k, v) => MapEntry(
            k.toString(),
            SplitOffsetRecord.fromJson(Map<String, dynamic>.from(v as Map)),
          ),
        );
      }
      if (map['holdings'] is List) {
        _holdings = (map['holdings'] as List)
            .whereType<Map>()
            .map((m) => InvestmentHolding.fromJson(Map<String, dynamic>.from(m)))
            .where((h) => h.symbol.isNotEmpty && h.quantity > 0)
            .toList();
      }
      final fx = (map['usdMyr'] as num?)?.toDouble();
      if (fx != null && fx > 1 && fx < 15) _usdMyr = fx;
      _lastSyncedSlot = map['lastSyncedSlot']?.toString();
      _quoteSource = (map['quoteSource'] ?? 'yahoo_eod').toString();
    } catch (_) {}
  }

  Future<void> loadForUser(String userId) async {
    if (userId.isEmpty) return;
    _userId = userId;
    await _restoreLocal(userId);
    _safeNotify();

    final client = SupabaseService().client;
    if (client == null || !_isValidUuid(userId)) return;

    try {
      final results = await Future.wait<dynamic>([
        client
            .from('trip_groups')
            .select('id, name, budget, note, created_at')
            .eq('user_id', userId),
        client
            .from('trip_group_transactions')
            .select('transaction_id, trip_id')
            .eq('user_id', userId),
        client
            .from('transaction_split_offsets')
            .select('transaction_id, mode, people_count, entries, updated_at')
            .eq('user_id', userId),
        client
            .from('investment_holdings')
            .select(
              'id, symbol, name, market, platform, currency, quantity, avg_cost, last_close_price, previous_close, last_synced_slot, last_synced_at',
            )
            .eq('user_id', userId),
      ]);

      final tripsRows = results[0] as List;
      final linkRows = results[1] as List;
      final offsetRows = results[2] as List;
      final holdingRows = results[3] as List;

      _trips = tripsRows
          .whereType<Map>()
          .map((m) => TripGroup.fromJson(Map<String, dynamic>.from(m)))
          .toList();

      final validTripIds = _trips.map((t) => t.id).toSet();
      _txTripLinks = {};
      for (final row in linkRows.whereType<Map>()) {
        final txId = (row['transaction_id'] ?? '').toString();
        final tripId = (row['trip_id'] ?? '').toString();
        if (txId.isNotEmpty && validTripIds.contains(tripId)) {
          _txTripLinks[txId] = tripId;
        }
      }

      _splitOffsets = {};
      for (final row in offsetRows.whereType<Map>()) {
        final txId = (row['transaction_id'] ?? '').toString();
        if (txId.isEmpty) continue;
        final rec = SplitOffsetRecord.fromJson(Map<String, dynamic>.from(row));
        if (rec.isEqual || rec.entries.isNotEmpty) {
          _splitOffsets[txId] = rec;
        }
      }

      _holdings = holdingRows
          .whereType<Map>()
          .map((m) => InvestmentHolding.fromJson(Map<String, dynamic>.from(m)))
          .where((h) => h.symbol.isNotEmpty && h.quantity > 0)
          .toList();

      for (final h in _holdings) {
        if (h.lastSyncedSlot != null && h.lastSyncedSlot!.isNotEmpty) {
          _lastSyncedSlot = h.lastSyncedSlot;
          break;
        }
      }

      _persistLocalAsync();
      _safeNotify();
    } catch (e) {
      debugPrint('[FinWiseExtensions] Cloud sync fallback: $e');
    }
  }

  void clear() {
    _userId = '';
    _trips = [];
    _txTripLinks = {};
    _splitOffsets = {};
    _holdings = [];
    _usdMyr = _defaultUsdMyr;
    _lastSyncedSlot = null;
    _safeNotify();
  }

  // ==================== TRIP GROUPS ====================

  TripGroup? getTripById(String? tripId) {
    if (tripId == null || tripId.isEmpty) return null;
    for (final t in _trips) {
      if (t.id == tripId) return t;
    }
    return null;
  }

  String? getTripIdForTx(String txId) => _txTripLinks[txId];

  TripGroup? getTripForTx(String txId) => getTripById(_txTripLinks[txId]);

  TripGroup createTrip({
    required String name,
    double? budget,
    String note = '',
  }) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw ArgumentError('Trip name is required.');
    final trip = TripGroup(
      id: 'trip_${_uuid.v4().substring(0, 8)}',
      name: cleanName.length > 60 ? cleanName.substring(0, 60) : cleanName,
      budget: (budget != null && budget > 0) ? MathExpressionParser.round2(budget) : null,
      note: note.trim(),
      createdAt: DateTime.now(),
    );
    _trips = [trip, ..._trips];
    _persistLocalAsync();
    _safeNotify();

    final client = SupabaseService().client;
    if (client != null && _isValidUuid(_userId)) {
      unawaited(
        client.from('trip_groups').upsert({
          'id': trip.id,
          'user_id': _userId,
          'name': trip.name,
          'budget': trip.budget,
          'note': trip.note,
        }).then<void>((_) {}, onError: (_) {}),
      );
    }
    return trip;
  }

  void updateTrip(String tripId, {String? name, double? budget, bool clearBudget = false, String? note}) {
    final idx = _trips.indexWhere((t) => t.id == tripId);
    if (idx == -1) return;
    final updated = _trips[idx].copyWith(
      name: name?.trim(),
      budget: budget,
      clearBudget: clearBudget,
      note: note?.trim(),
    );
    final next = List<TripGroup>.from(_trips);
    next[idx] = updated;
    _trips = next;
    _persistLocalAsync();
    _safeNotify();

    final client = SupabaseService().client;
    if (client != null && _isValidUuid(_userId)) {
      unawaited(
        client.from('trip_groups').upsert({
          'id': updated.id,
          'user_id': _userId,
          'name': updated.name,
          'budget': updated.budget,
          'note': updated.note,
        }).then<void>((_) {}, onError: (_) {}),
      );
    }
  }

  void deleteTrip(String tripId) {
    _trips = _trips.where((t) => t.id != tripId).toList();
    _txTripLinks.removeWhere((_, v) => v == tripId);
    _persistLocalAsync();
    _safeNotify();

    final client = SupabaseService().client;
    if (client != null && _isValidUuid(_userId)) {
      unawaited(
        client
            .from('trip_groups')
            .delete()
            .eq('id', tripId)
            .eq('user_id', _userId)
            .then<void>((_) {}, onError: (_) {}),
      );
    }
  }

  void linkTxToTrip(String txId, String? tripId) {
    if (tripId == null || tripId.isEmpty) {
      unlinkTxFromTrip(txId);
      return;
    }
    if (getTripById(tripId) == null) return;
    _txTripLinks[txId] = tripId;
    _persistLocalAsync();
    _safeNotify();

    final client = SupabaseService().client;
    if (client != null && _isValidUuid(_userId) && _isValidUuid(txId)) {
      unawaited(
        client.from('trip_group_transactions').upsert({
          'transaction_id': txId,
          'trip_id': tripId,
          'user_id': _userId,
        }).then<void>((_) {}, onError: (_) {}),
      );
    }
  }

  void unlinkTxFromTrip(String txId) {
    if (_txTripLinks.remove(txId) == null) return;
    _persistLocalAsync();
    _safeNotify();

    final client = SupabaseService().client;
    if (client != null && _isValidUuid(_userId) && _isValidUuid(txId)) {
      unawaited(
        client
            .from('trip_group_transactions')
            .delete()
            .eq('transaction_id', txId)
            .eq('user_id', _userId)
            .then<void>((_) {}, onError: (_) {}),
      );
    }
  }

  void setTripTransactions(
    String tripId,
    List<TransactionRecord> allTransactions,
    Set<String> selectedIds,
  ) {
    if (getTripById(tripId) == null) return;
    final toUpsert = <String>[];
    final toDelete = <String>[];

    for (final tx in allTransactions) {
      if (!tx.isExpense) continue;
      final current = _txTripLinks[tx.id];
      final want = selectedIds.contains(tx.id);
      if (want) {
        if (current != tripId) toUpsert.add(tx.id);
        _txTripLinks[tx.id] = tripId;
      } else if (current == tripId) {
        _txTripLinks.remove(tx.id);
        toDelete.add(tx.id);
      }
    }

    _persistLocalAsync();
    _safeNotify();

    final client = SupabaseService().client;
    if (client != null && _isValidUuid(_userId)) {
      for (final id in toUpsert) {
        if (!_isValidUuid(id)) continue;
        unawaited(
          client.from('trip_group_transactions').upsert({
            'transaction_id': id,
            'trip_id': tripId,
            'user_id': _userId,
          }).then<void>((_) {}, onError: (_) {}),
        );
      }
      for (final id in toDelete) {
        if (!_isValidUuid(id)) continue;
        unawaited(
          client
              .from('trip_group_transactions')
              .delete()
              .eq('transaction_id', id)
              .eq('user_id', _userId)
              .then<void>((_) {}, onError: (_) {}),
        );
      }
    }
  }

  String _formatMonthLabel(String ym) {
    final parts = ym.split('-');
    if (parts.length != 2) return ym;
    final m = int.tryParse(parts[1]) ?? 1;
    final name = _months[(m - 1).clamp(0, 11)];
    return '$name ${parts[0]}';
  }

  TripStats computeTripStats(String tripId, List<TransactionRecord> allTransactions) {
    final linked = allTransactions
        .where((tx) => tx.isExpense && _txTripLinks[tx.id] == tripId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final monthTotals = <String, double>{};
    final monthCounts = <String, int>{};
    double total = 0;

    for (final tx in linked) {
      final amt = effectiveExpenseAmount(tx);
      total = MathExpressionParser.round2(total + amt);
      final ym =
          '${tx.date.year.toString().padLeft(4, '0')}-${tx.date.month.toString().padLeft(2, '0')}';
      monthTotals[ym] = MathExpressionParser.round2((monthTotals[ym] ?? 0) + amt);
      monthCounts[ym] = (monthCounts[ym] ?? 0) + 1;
    }

    final sortedKeys = monthTotals.keys.toList()..sort();
    final buckets = sortedKeys
        .map(
          (ym) => TripMonthBucket(
            monthKey: ym,
            label: _formatMonthLabel(ym),
            total: monthTotals[ym]!,
            count: monthCounts[ym]!,
          ),
        )
        .toList();

    final dateSpan = buckets.isEmpty
        ? 'No expenses yet'
        : (buckets.length == 1
            ? buckets.first.label
            : '${buckets.first.label} – ${buckets.last.label}');

    return TripStats(
      total: total,
      count: linked.length,
      transactions: linked,
      byMonth: buckets,
      dateSpan: dateSpan,
    );
  }

  // ==================== SPLIT / PAYBACK OFFSETS ====================

  SplitOffsetRecord? getSplitRecord(String txId) => _splitOffsets[txId];

  void saveSplitRecord(String txId, SplitOffsetRecord? record) {
    if (record == null || (!record.isEqual && record.entries.isEmpty)) {
      removeSplitRecord(txId);
      return;
    }
    _splitOffsets[txId] = record;
    _persistLocalAsync();
    _safeNotify();

    final client = SupabaseService().client;
    if (client != null && _isValidUuid(_userId) && _isValidUuid(txId)) {
      unawaited(
        client.from('transaction_split_offsets').upsert({
          'transaction_id': txId,
          'user_id': _userId,
          'mode': record.isEqual ? 'equal' : 'payback',
          'people_count': record.isEqual ? record.peopleCount.clamp(2, 99) : 1,
          'entries': record.entries.map((e) => e.toJson()).toList(),
        }).then<void>((_) {}, onError: (_) {}),
      );
    }
  }

  void removeSplitRecord(String txId) {
    if (_splitOffsets.remove(txId) == null) return;
    _persistLocalAsync();
    _safeNotify();

    final client = SupabaseService().client;
    if (client != null && _isValidUuid(_userId) && _isValidUuid(txId)) {
      unawaited(
        client
            .from('transaction_split_offsets')
            .delete()
            .eq('transaction_id', txId)
            .eq('user_id', _userId)
            .then<void>((_) {}, onError: (_) {}),
      );
    }
  }

  ParsedPaybackResult appendPaybacks(String txId, String rawInput) {
    final parsed = MathExpressionParser.parsePaybackEntries(rawInput);
    if (!parsed.ok) return parsed;
    final now = DateTime.now();
    final existing = _splitOffsets[txId];
    final added = parsed.terms
        .map(
          (t) => PaybackEntry(
            id: 'pb_${_uuid.v4().substring(0, 8)}',
            amount: t.amount,
            expr: t.expr,
            addedAt: now,
          ),
        )
        .toList();
    final next = SplitOffsetRecord(
      mode: existing?.mode ?? 'payback',
      peopleCount: existing?.peopleCount ?? 1,
      entries: [...(existing?.entries ?? const []), ...added],
      updatedAt: now,
    );
    saveSplitRecord(txId, next);
    return parsed;
  }

  void removePaybackEntry(String txId, String entryId) {
    final existing = _splitOffsets[txId];
    if (existing == null) return;
    final nextEntries =
        existing.entries.where((e) => e.id != entryId).toList();
    saveSplitRecord(
      txId,
      SplitOffsetRecord(
        mode: existing.mode,
        peopleCount: existing.peopleCount,
        entries: nextEntries,
        updatedAt: DateTime.now(),
      ),
    );
  }

  TxNetSummary computeTxNetSummary(TransactionRecord tx) {
    final paid = MathExpressionParser.round2(tx.amount);
    if (!tx.isExpense) {
      return TxNetSummary(
        paidAmount: paid,
        receivedTotal: 0,
        netAmount: paid,
        equalShare: paid,
        expectedFromOthers: 0,
        pendingFromOthers: 0,
        hasOffset: false,
      );
    }
    final rec = _splitOffsets[tx.id];
    if (rec == null) {
      return TxNetSummary(
        paidAmount: paid,
        receivedTotal: 0,
        netAmount: paid,
        equalShare: paid,
        expectedFromOthers: 0,
        pendingFromOthers: 0,
        hasOffset: false,
      );
    }
    final received = MathExpressionParser.round2(
      rec.entries.fold<double>(0, (s, e) => s + e.amount),
    );
    final net = MathExpressionParser.round2((paid - received).clamp(0, paid));
    final equalShare =
        rec.isEqual ? MathExpressionParser.round2(paid / rec.peopleCount) : paid;
    final expected =
        rec.isEqual ? MathExpressionParser.round2((paid - equalShare).clamp(0, paid)) : 0.0;
    final pending = rec.isEqual
        ? MathExpressionParser.round2((expected - received).clamp(0, expected))
        : 0.0;

    return TxNetSummary(
      paidAmount: paid,
      receivedTotal: received,
      netAmount: net,
      equalShare: equalShare,
      expectedFromOthers: expected,
      pendingFromOthers: pending,
      hasOffset: received > 0 || rec.isEqual,
      record: rec,
    );
  }

  double effectiveExpenseAmount(TransactionRecord tx) {
    if (!tx.isExpense) return MathExpressionParser.round2(tx.amount);
    return computeTxNetSummary(tx).netAmount;
  }

  // ==================== INVESTING (MOOMOO · 7PM MYT EOD) ====================

  InvestmentHolding? getHoldingById(String id) {
    for (final h in _holdings) {
      if (h.id == id) return h;
    }
    return null;
  }

  void _cloudUpsertHolding(InvestmentHolding h) {
    final client = SupabaseService().client;
    if (client == null || !_isValidUuid(_userId)) return;
    unawaited(
      client.from('investment_holdings').upsert({
        'id': h.id,
        'user_id': _userId,
        'symbol': h.symbol,
        'name': h.name,
        'market': h.market,
        'platform': h.platform,
        'currency': h.currency,
        'quantity': h.quantity,
        'avg_cost': h.avgCost,
        'last_close_price': h.lastClosePrice,
        'previous_close': h.previousClose,
        'last_synced_slot': h.lastSyncedSlot,
        'last_synced_at': h.lastSyncedAt?.toIso8601String(),
      }).then<void>((_) {}, onError: (_) {}),
    );
  }

  InvestmentHolding addHolding({
    required String symbol,
    required String name,
    required String market,
    String platform = 'Moomoo',
    required double quantity,
    required double avgCost,
  }) {
    final normSym = normalizeStockSymbol(symbol, market: market);
    final mkt = (market == 'US' || market == 'OTHER') ? market : 'MY';
    final h = InvestmentHolding(
      id: 'inv_${_uuid.v4().substring(0, 8)}',
      symbol: normSym,
      name: name.trim().isEmpty ? normSym : name.trim(),
      market: mkt,
      platform: platform.trim().isEmpty ? 'Moomoo' : platform.trim(),
      currency: mkt == 'US' ? 'USD' : 'MYR',
      quantity: quantity,
      avgCost: MathExpressionParser.round4(avgCost),
    );
    _holdings = [h, ..._holdings];
    _persistLocalAsync();
    _safeNotify();
    _cloudUpsertHolding(h);
    return h;
  }

  void updateHolding(
    String id, {
    String? symbol,
    String? name,
    String? market,
    String? platform,
    double? quantity,
    double? avgCost,
  }) {
    final idx = _holdings.indexWhere((h) => h.id == id);
    if (idx == -1) return;
    final prev = _holdings[idx];
    final nextMkt = market ?? prev.market;
    final updated = prev.copyWith(
      symbol: symbol != null ? normalizeStockSymbol(symbol, market: nextMkt) : null,
      name: name?.trim(),
      market: nextMkt,
      currency: nextMkt == 'US' ? 'USD' : 'MYR',
      platform: platform?.trim(),
      quantity: quantity,
      avgCost: avgCost != null ? MathExpressionParser.round4(avgCost) : null,
    );
    final next = List<InvestmentHolding>.from(_holdings);
    next[idx] = updated;
    _holdings = next;
    _persistLocalAsync();
    _safeNotify();
    _cloudUpsertHolding(updated);
  }

  InvestmentHolding? buyMoreHolding(String id, double addedQty, double buyPrice) {
    final existing = getHoldingById(id);
    if (existing == null || addedQty <= 0 || buyPrice < 0) return null;
    final newQty = existing.quantity + addedQty;
    final newAvg = MathExpressionParser.round4(
      ((existing.quantity * existing.avgCost) + (addedQty * buyPrice)) / newQty,
    );
    updateHolding(id, quantity: newQty, avgCost: newAvg);
    return getHoldingById(id);
  }

  void deleteHolding(String id) {
    _holdings = _holdings.where((h) => h.id != id).toList();
    _persistLocalAsync();
    _safeNotify();

    final client = SupabaseService().client;
    if (client != null && _isValidUuid(_userId)) {
      unawaited(
        client
            .from('investment_holdings')
            .delete()
            .eq('id', id)
            .eq('user_id', _userId)
            .then<void>((_) {}, onError: (_) {}),
      );
    }
  }

  HoldingMetrics computeHoldingMetrics(InvestmentHolding h, [double? fxOverride]) {
    final fx = (fxOverride != null && fxOverride > 1) ? fxOverride : _usdMyr;
    final rate = h.currency.toUpperCase() == 'USD' ? fx : 1.0;
    final hasQuote = (h.lastClosePrice ?? 0) > 0;
    final currPrice = hasQuote ? h.lastClosePrice! : h.avgCost;
    final prevClose = (h.previousClose ?? 0) > 0 ? h.previousClose! : currPrice;
    final costLocal = MathExpressionParser.round2(h.quantity * h.avgCost);
    final mvLocal = MathExpressionParser.round2(h.quantity * currPrice);
    final pnlLocal = MathExpressionParser.round2(mvLocal - costLocal);
    final pnlPct = costLocal > 0 ? MathExpressionParser.round2((pnlLocal / costLocal) * 100) : 0.0;
    final dayDiff = hasQuote ? (currPrice - prevClose) : 0.0;
    final dayLocal = MathExpressionParser.round2(h.quantity * dayDiff);
    final dayPct = (hasQuote && prevClose > 0)
        ? MathExpressionParser.round2((dayDiff / prevClose) * 100)
        : 0.0;

    return HoldingMetrics(
      hasQuote: hasQuote,
      currentPrice: currPrice,
      previousClose: prevClose,
      costLocal: costLocal,
      marketValueLocal: mvLocal,
      pnlLocal: pnlLocal,
      pnlPct: pnlPct,
      costMyr: MathExpressionParser.round2(costLocal * rate),
      marketValueMyr: MathExpressionParser.round2(mvLocal * rate),
      pnlMyr: MathExpressionParser.round2(pnlLocal * rate),
      dayChangeLocal: dayLocal,
      dayChangeMyr: MathExpressionParser.round2(dayLocal * rate),
      dayChangePct: dayPct,
    );
  }

  PortfolioSummary computePortfolioSummary() {
    double totalMv = 0;
    double totalCost = 0;
    double totalDay = 0;
    for (final h in _holdings) {
      final m = computeHoldingMetrics(h);
      totalMv = MathExpressionParser.round2(totalMv + m.marketValueMyr);
      totalCost = MathExpressionParser.round2(totalCost + m.costMyr);
      totalDay = MathExpressionParser.round2(totalDay + m.dayChangeMyr);
    }
    final pnl = MathExpressionParser.round2(totalMv - totalCost);
    final pnlPct = totalCost > 0 ? MathExpressionParser.round2((pnl / totalCost) * 100) : 0.0;
    final prevMv = MathExpressionParser.round2(totalMv - totalDay);
    final dayPct = prevMv > 0 ? MathExpressionParser.round2((totalDay / prevMv) * 100) : 0.0;
    return PortfolioSummary(
      usdMyr: _usdMyr,
      totalValueMyr: totalMv,
      totalCostMyr: totalCost,
      totalPnlMyr: pnl,
      totalPnlPct: pnlPct,
      totalDayChangeMyr: totalDay,
      totalDayChangePct: dayPct,
    );
  }

  Future<int> syncInvestingQuotes({bool force = false}) async {
    if (_isSyncingQuotes || _holdings.isEmpty) return 0;
    _isSyncingQuotes = true;
    _safeNotify();
    int updatedCount = 0;

    try {
      final symbols = _holdings.map((h) => h.symbol).toSet().toList();
      final uri = Uri.parse('$_apiBase/api/investing-eod');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'symbols': symbols,
              'force': force ? '1' : '0',
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is Map) {
          final fx = (data['usdMyr'] as num?)?.toDouble();
          if (fx != null && fx > 1 && fx < 15) _usdMyr = MathExpressionParser.round4(fx);
          final slot = (data['slot'] ?? getLatestMyt7pmSlot()).toString();
          _lastSyncedSlot = slot;
          _quoteSource = (data['provider'] ?? 'yahoo_eod').toString();
          final quotes = data['quotes'] is Map ? (data['quotes'] as Map) : {};
          final now = DateTime.now();

          final next = <InvestmentHolding>[];
          for (final h in _holdings) {
            final q = quotes[h.symbol];
            if (q is Map && (q['price'] as num?) != null && (q['price'] as num) > 0) {
              final updated = h.copyWith(
                lastClosePrice: (q['price'] as num).toDouble(),
                previousClose: (q['previousClose'] as num?)?.toDouble() ??
                    (q['price'] as num).toDouble(),
                lastSyncedSlot: slot,
                lastSyncedAt: now,
              );
              next.add(updated);
              _cloudUpsertHolding(updated);
              updatedCount += 1;
            } else {
              next.add(h);
            }
          }
          _holdings = next;
          _persistLocalAsync();
        }
      }
    } catch (e) {
      debugPrint('[FinWiseExtensions] Quote sync error: $e');
    } finally {
      _isSyncingQuotes = false;
      _safeNotify();
    }
    return updatedCount;
  }

  /// Replaces local extension state with a fresh sample dataset in Demo Mode.
  void replaceStateForDemo({
    required List<TripGroup> trips,
    required Map<String, String> txTripLinks,
    required Map<String, SplitOffsetRecord> splitOffsets,
    required List<InvestmentHolding> holdings,
  }) {
    _trips = List<TripGroup>.from(trips);
    _txTripLinks
      ..clear()
      ..addAll(txTripLinks);
    _splitOffsets = Map<String, SplitOffsetRecord>.from(splitOffsets);
    _holdings = List<InvestmentHolding>.from(holdings);
    _persistLocalAsync();
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
