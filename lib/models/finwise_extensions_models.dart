import 'transaction_record.dart';

class TripGroup {
  final String id;
  final String name;
  final double? budget;
  final String note;
  final DateTime createdAt;

  const TripGroup({
    required this.id,
    required this.name,
    this.budget,
    this.note = '',
    required this.createdAt,
  });

  TripGroup copyWith({
    String? name,
    double? budget,
    bool clearBudget = false,
    String? note,
  }) {
    return TripGroup(
      id: id,
      name: name ?? this.name,
      budget: clearBudget ? null : (budget ?? this.budget),
      note: note ?? this.note,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'budget': budget,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TripGroup.fromJson(Map<String, dynamic> json) {
    final budgetRaw = json['budget'];
    final budgetVal = budgetRaw is num
        ? budgetRaw.toDouble()
        : double.tryParse(budgetRaw?.toString() ?? '');
    return TripGroup(
      id: json['id'].toString(),
      name: (json['name'] ?? 'Trip').toString().trim(),
      budget: (budgetVal != null && budgetVal > 0) ? budgetVal : null,
      note: (json['note'] ?? '').toString().trim(),
      createdAt: DateTime.tryParse(
            (json['createdAt'] ?? json['created_at'] ?? '').toString(),
          ) ??
          DateTime.now(),
    );
  }
}

class TripMonthBucket {
  final String monthKey;
  final String label;
  final double total;
  final int count;

  const TripMonthBucket({
    required this.monthKey,
    required this.label,
    required this.total,
    required this.count,
  });
}

class TripStats {
  final double total;
  final int count;
  final List<TransactionRecord> transactions;
  final List<TripMonthBucket> byMonth;
  final String dateSpan;

  const TripStats({
    required this.total,
    required this.count,
    required this.transactions,
    required this.byMonth,
    required this.dateSpan,
  });
}

class PaybackEntry {
  final String id;
  final double amount;
  final String expr;
  final String note;
  final DateTime addedAt;

  const PaybackEntry({
    required this.id,
    required this.amount,
    this.expr = '',
    this.note = '',
    required this.addedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'expr': expr,
        'note': note,
        'addedAt': addedAt.toIso8601String(),
      };

  factory PaybackEntry.fromJson(Map<String, dynamic> json) {
    final amt = json['amount'] is num
        ? (json['amount'] as num).toDouble()
        : (double.tryParse(json['amount']?.toString() ?? '') ?? 0);
    return PaybackEntry(
      id: (json['id'] ?? '').toString(),
      amount: amt,
      expr: (json['expr'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      addedAt: DateTime.tryParse((json['addedAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class SplitOffsetRecord {
  final String mode; // 'payback' | 'equal'
  final int peopleCount;
  final List<PaybackEntry> entries;
  final DateTime updatedAt;

  const SplitOffsetRecord({
    required this.mode,
    this.peopleCount = 1,
    this.entries = const [],
    required this.updatedAt,
  });

  bool get isEqual => mode == 'equal' && peopleCount >= 2;

  Map<String, dynamic> toJson() => {
        'mode': mode == 'equal' ? 'equal' : 'payback',
        'peopleCount': isEqual ? peopleCount : 1,
        'entries': entries.map((e) => e.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SplitOffsetRecord.fromJson(Map<String, dynamic> json) {
    final mode = json['mode'] == 'equal' ? 'equal' : 'payback';
    final rawPeople = json['peopleCount'] ?? json['people_count'] ?? 1;
    final people = rawPeople is int
        ? rawPeople
        : (int.tryParse(rawPeople.toString()) ?? 1);
    final rawEntries = json['entries'];
    final entries = <PaybackEntry>[];
    if (rawEntries is List) {
      for (final item in rawEntries) {
        if (item is Map) {
          final parsed = PaybackEntry.fromJson(Map<String, dynamic>.from(item));
          if (parsed.amount > 0) entries.add(parsed);
        }
      }
    }
    return SplitOffsetRecord(
      mode: mode,
      peopleCount: mode == 'equal' ? people.clamp(2, 99) : 1,
      entries: entries,
      updatedAt: DateTime.tryParse(
            (json['updatedAt'] ?? json['updated_at'] ?? '').toString(),
          ) ??
          DateTime.now(),
    );
  }
}

class TxNetSummary {
  final double paidAmount;
  final double receivedTotal;
  final double netAmount;
  final double equalShare;
  final double expectedFromOthers;
  final double pendingFromOthers;
  final bool hasOffset;
  final SplitOffsetRecord? record;

  const TxNetSummary({
    required this.paidAmount,
    required this.receivedTotal,
    required this.netAmount,
    required this.equalShare,
    required this.expectedFromOthers,
    required this.pendingFromOthers,
    required this.hasOffset,
    this.record,
  });
}

class PopularStock {
  final String symbol;
  final String code;
  final String name;
  final String fullName;
  final String market; // 'MY' | 'US'
  final String currency; // 'MYR' | 'USD'

  const PopularStock({
    required this.symbol,
    required this.code,
    required this.name,
    required this.fullName,
    required this.market,
    required this.currency,
  });
}

const List<PopularStock> kPopularStocks = [
  PopularStock(symbol: '1155.KL', code: '1155', name: 'Maybank', fullName: 'Malayan Banking Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '1295.KL', code: '1295', name: 'Public Bank', fullName: 'Public Bank Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '1023.KL', code: '1023', name: 'CIMB', fullName: 'CIMB Group Holdings', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '5347.KL', code: '5347', name: 'Tenaga Nasional', fullName: 'Tenaga Nasional Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '5819.KL', code: '5819', name: 'Hong Leong Bank', fullName: 'Hong Leong Bank Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '1066.KL', code: '1066', name: 'RHB Bank', fullName: 'RHB Bank Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '6033.KL', code: '6033', name: 'Petronas Gas', fullName: 'PETRONAS Gas Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '8869.KL', code: '8869', name: 'Press Metal', fullName: 'Press Metal Aluminium', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '5225.KL', code: '5225', name: 'IHH Healthcare', fullName: 'IHH Healthcare Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '5398.KL', code: '5398', name: 'Gamuda', fullName: 'Gamuda Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '5211.KL', code: '5211', name: 'Sunway', fullName: 'Sunway Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '6742.KL', code: '6742', name: 'YTL Power', fullName: 'YTL Power International', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '6012.KL', code: '6012', name: 'Maxis', fullName: 'Maxis Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '6947.KL', code: '6947', name: 'CelcomDigi', fullName: 'CelcomDigi Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '5296.KL', code: '5296', name: 'Mr DIY', fullName: 'MR D.I.Y. Group (M)', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '4707.KL', code: '4707', name: 'Nestle MY', fullName: 'Nestle (Malaysia) Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: '3182.KL', code: '3182', name: 'Genting', fullName: 'Genting Berhad', market: 'MY', currency: 'MYR'),
  PopularStock(symbol: 'NVDA', code: 'NVDA', name: 'NVIDIA', fullName: 'NVIDIA Corporation', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'AAPL', code: 'AAPL', name: 'Apple', fullName: 'Apple Inc.', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'MSFT', code: 'MSFT', name: 'Microsoft', fullName: 'Microsoft Corporation', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'GOOGL', code: 'GOOGL', name: 'Alphabet', fullName: 'Alphabet Inc. (Google)', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'AMZN', code: 'AMZN', name: 'Amazon', fullName: 'Amazon.com, Inc.', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'META', code: 'META', name: 'Meta', fullName: 'Meta Platforms, Inc.', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'TSLA', code: 'TSLA', name: 'Tesla', fullName: 'Tesla, Inc.', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'VOO', code: 'VOO', name: 'Vanguard S&P 500', fullName: 'Vanguard S&P 500 ETF', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'SPY', code: 'SPY', name: 'SPDR S&P 500', fullName: 'SPDR S&P 500 ETF Trust', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'QQQ', code: 'QQQ', name: 'Invesco QQQ', fullName: 'Invesco QQQ Trust', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'AMD', code: 'AMD', name: 'AMD', fullName: 'Advanced Micro Devices', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'TSM', code: 'TSM', name: 'TSMC', fullName: 'Taiwan Semiconductor', market: 'US', currency: 'USD'),
  PopularStock(symbol: 'PLTR', code: 'PLTR', name: 'Palantir', fullName: 'Palantir Technologies', market: 'US', currency: 'USD'),
];

String normalizeStockSymbol(String rawSymbol, {String market = ''}) {
  var sym = rawSymbol.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');
  if (sym.isEmpty) return '';
  if (RegExp(r'^\d{4}$').hasMatch(sym) &&
      (market.isEmpty || market.toUpperCase() == 'MY')) {
    sym = '$sym.KL';
  }
  if (RegExp(r'^\d{4}\.KLSE$').hasMatch(sym)) {
    sym = sym.replaceFirst(RegExp(r'\.KLSE$'), '.KL');
  }
  return sym;
}

String getLatestMyt7pmSlot([DateTime? now]) {
  final utc = (now ?? DateTime.now()).toUtc();
  final myt = utc.add(const Duration(hours: 8));
  final slotDate = myt.hour < 19 ? myt.subtract(const Duration(days: 1)) : myt;
  final y = slotDate.year.toString().padLeft(4, '0');
  final m = slotDate.month.toString().padLeft(2, '0');
  final d = slotDate.day.toString().padLeft(2, '0');
  return '$y-$m-$d 19:00 MYT';
}

class NextMytSlot {
  final String slot;
  final Duration timeUntil;

  const NextMytSlot({required this.slot, required this.timeUntil});
}

NextMytSlot getNextMyt7pmSlot([DateTime? now]) {
  final utc = (now ?? DateTime.now()).toUtc();
  final myt = utc.add(const Duration(hours: 8));
  final targetDate = myt.hour >= 19 ? myt.add(const Duration(days: 1)) : myt;
  final targetUtc = DateTime.utc(targetDate.year, targetDate.month, targetDate.day, 11);
  final y = targetDate.year.toString().padLeft(4, '0');
  final m = targetDate.month.toString().padLeft(2, '0');
  final d = targetDate.day.toString().padLeft(2, '0');
  final diff = targetUtc.difference(utc);
  return NextMytSlot(
    slot: '$y-$m-$d 19:00 MYT',
    timeUntil: diff.isNegative ? Duration.zero : diff,
  );
}

class InvestmentHolding {
  final String id;
  final String symbol;
  final String name;
  final String market; // 'MY' | 'US' | 'OTHER'
  final String platform;
  final String currency; // 'MYR' | 'USD'
  final double quantity;
  final double avgCost;
  final double? lastClosePrice;
  final double? previousClose;
  final String? lastSyncedSlot;
  final DateTime? lastSyncedAt;

  const InvestmentHolding({
    required this.id,
    required this.symbol,
    required this.name,
    required this.market,
    this.platform = 'Moomoo',
    required this.currency,
    required this.quantity,
    required this.avgCost,
    this.lastClosePrice,
    this.previousClose,
    this.lastSyncedSlot,
    this.lastSyncedAt,
  });

  InvestmentHolding copyWith({
    String? symbol,
    String? name,
    String? market,
    String? platform,
    String? currency,
    double? quantity,
    double? avgCost,
    double? lastClosePrice,
    double? previousClose,
    String? lastSyncedSlot,
    DateTime? lastSyncedAt,
  }) {
    return InvestmentHolding(
      id: id,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      market: market ?? this.market,
      platform: platform ?? this.platform,
      currency: currency ?? this.currency,
      quantity: quantity ?? this.quantity,
      avgCost: avgCost ?? this.avgCost,
      lastClosePrice: lastClosePrice ?? this.lastClosePrice,
      previousClose: previousClose ?? this.previousClose,
      lastSyncedSlot: lastSyncedSlot ?? this.lastSyncedSlot,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'name': name,
        'market': market,
        'platform': platform,
        'currency': currency,
        'quantity': quantity,
        'avgCost': avgCost,
        'lastClosePrice': lastClosePrice,
        'previousClose': previousClose,
        'lastSyncedSlot': lastSyncedSlot,
        'lastSyncedAt': lastSyncedAt?.toIso8601String(),
      };

  factory InvestmentHolding.fromJson(Map<String, dynamic> json) {
    double? toOptDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    final market = (json['market'] ?? 'MY').toString().toUpperCase();
    final sym = normalizeStockSymbol((json['symbol'] ?? '').toString(), market: market);
    final currency = (json['currency'] ?? (market == 'US' ? 'USD' : 'MYR'))
        .toString()
        .toUpperCase();
    return InvestmentHolding(
      id: json['id'].toString(),
      symbol: sym,
      name: (json['name'] ?? sym).toString(),
      market: (market == 'US' || market == 'OTHER') ? market : 'MY',
      platform: (json['platform'] ?? 'Moomoo').toString(),
      currency: currency,
      quantity: toOptDouble(json['quantity']) ?? 0,
      avgCost: toOptDouble(json['avgCost'] ?? json['avg_cost']) ?? 0,
      lastClosePrice: toOptDouble(json['lastClosePrice'] ?? json['last_close_price']),
      previousClose: toOptDouble(json['previousClose'] ?? json['previous_close']),
      lastSyncedSlot: (json['lastSyncedSlot'] ?? json['last_synced_slot'])?.toString(),
      lastSyncedAt: DateTime.tryParse(
        (json['lastSyncedAt'] ?? json['last_synced_at'] ?? '').toString(),
      ),
    );
  }
}

class HoldingMetrics {
  final bool hasQuote;
  final double currentPrice;
  final double previousClose;
  final double costLocal;
  final double marketValueLocal;
  final double pnlLocal;
  final double pnlPct;
  final double costMyr;
  final double marketValueMyr;
  final double pnlMyr;
  final double dayChangeLocal;
  final double dayChangeMyr;
  final double dayChangePct;

  const HoldingMetrics({
    required this.hasQuote,
    required this.currentPrice,
    required this.previousClose,
    required this.costLocal,
    required this.marketValueLocal,
    required this.pnlLocal,
    required this.pnlPct,
    required this.costMyr,
    required this.marketValueMyr,
    required this.pnlMyr,
    required this.dayChangeLocal,
    required this.dayChangeMyr,
    required this.dayChangePct,
  });
}

class PortfolioSummary {
  final double usdMyr;
  final double totalValueMyr;
  final double totalCostMyr;
  final double totalPnlMyr;
  final double totalPnlPct;
  final double totalDayChangeMyr;
  final double totalDayChangePct;

  const PortfolioSummary({
    required this.usdMyr,
    required this.totalValueMyr,
    required this.totalCostMyr,
    required this.totalPnlMyr,
    required this.totalPnlPct,
    required this.totalDayChangeMyr,
    required this.totalDayChangePct,
  });
}
