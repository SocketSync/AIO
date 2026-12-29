import 'transaction_record.dart';

class SmartTrip {
  final String id;
  final String name;
  final bool excludeFromMonthlyBudget;
  final List<String> transactionIds;
  final String? notes;
  final DateTime createdAt;

  const SmartTrip({
    required this.id,
    required this.name,
    this.excludeFromMonthlyBudget = true,
    this.transactionIds = const [],
    this.notes,
    required this.createdAt,
  });

  SmartTrip copyWith({
    String? id,
    String? name,
    bool? excludeFromMonthlyBudget,
    List<String>? transactionIds,
    String? notes,
    DateTime? createdAt,
  }) {
    return SmartTrip(
      id: id ?? this.id,
      name: name ?? this.name,
      excludeFromMonthlyBudget:
          excludeFromMonthlyBudget ?? this.excludeFromMonthlyBudget,
      transactionIds: transactionIds ?? this.transactionIds,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'excludeFromMonthlyBudget': excludeFromMonthlyBudget,
        'transactionIds': transactionIds,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SmartTrip.fromJson(Map<String, dynamic> json) => SmartTrip(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? 'Untitled Trip').toString(),
        excludeFromMonthlyBudget:
            json['excludeFromMonthlyBudget'] is bool
                ? json['excludeFromMonthlyBudget'] as bool
                : true,
        transactionIds: (json['transactionIds'] is List)
            ? (json['transactionIds'] as List)
                .map((e) => e.toString())
                .toList()
            : const [],
        notes: json['notes']?.toString(),
        createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
            DateTime.now(),
      );
}

class ReimbursementEntry {
  final String id;
  final String payerName;
  final double amount;
  final DateTime date;
  final String accountName;
  final String? note;

  const ReimbursementEntry({
    required this.id,
    required this.payerName,
    required this.amount,
    required this.date,
    required this.accountName,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'payerName': payerName,
        'amount': amount,
        'date': date.toIso8601String(),
        'accountName': accountName,
        'note': note,
      };

  factory ReimbursementEntry.fromJson(Map<String, dynamic> json) =>
      ReimbursementEntry(
        id: (json['id'] ?? '').toString(),
        payerName: (json['payerName'] ?? 'Friend').toString(),
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        date: DateTime.tryParse((json['date'] ?? '').toString()) ??
            DateTime.now(),
        accountName: (json['accountName'] ?? 'TNG eWallet').toString(),
        note: json['note']?.toString(),
      );
}

class ReimbursementOffset {
  final String id;
  final String? transactionId;
  final String transactionTitle;
  final double paidAmount;
  final double expectedRecovery;
  final List<ReimbursementEntry> entries;
  final DateTime createdAt;

  const ReimbursementOffset({
    required this.id,
    this.transactionId,
    required this.transactionTitle,
    required this.paidAmount,
    required this.expectedRecovery,
    this.entries = const [],
    required this.createdAt,
  });

  double get totalRecovered => entries.fold(
      0.0, (sum, e) => sum + (e.amount.isFinite && e.amount > 0 ? e.amount : 0));

  double get netPersonalExpense =>
      (paidAmount - totalRecovered).clamp(0.0, double.infinity);

  double get pendingRecovery =>
      (expectedRecovery - totalRecovered).clamp(0.0, double.infinity);

  bool get isSettled => expectedRecovery > 0
      ? totalRecovered >= expectedRecovery - 0.005
      : totalRecovered > 0;

  ReimbursementOffset copyWith({
    String? id,
    String? transactionId,
    String? transactionTitle,
    double? paidAmount,
    double? expectedRecovery,
    List<ReimbursementEntry>? entries,
    DateTime? createdAt,
  }) {
    return ReimbursementOffset(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      transactionTitle: transactionTitle ?? this.transactionTitle,
      paidAmount: paidAmount ?? this.paidAmount,
      expectedRecovery: expectedRecovery ?? this.expectedRecovery,
      entries: entries ?? this.entries,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'transactionId': transactionId,
        'transactionTitle': transactionTitle,
        'paidAmount': paidAmount,
        'expectedRecovery': expectedRecovery,
        'entries': entries.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory ReimbursementOffset.fromJson(Map<String, dynamic> json) =>
      ReimbursementOffset(
        id: (json['id'] ?? '').toString(),
        transactionId: json['transactionId']?.toString(),
        transactionTitle: (json['transactionTitle'] ?? 'Shared Bill').toString(),
        paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
        expectedRecovery: (json['expectedRecovery'] as num?)?.toDouble() ?? 0.0,
        entries: (json['entries'] is List)
            ? (json['entries'] as List)
                .whereType<Map>()
                .map((m) =>
                    ReimbursementEntry.fromJson(Map<String, dynamic>.from(m)))
                .toList()
            : const [],
        createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
            DateTime.now(),
      );
}

class AccountTransfer {
  final String id;
  final String fromAccount;
  final String toAccount;
  final double amount;
  final DateTime date;
  final String? notes;

  const AccountTransfer({
    required this.id,
    required this.fromAccount,
    required this.toAccount,
    required this.amount,
    required this.date,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromAccount': fromAccount,
        'toAccount': toAccount,
        'amount': amount,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory AccountTransfer.fromJson(Map<String, dynamic> json) =>
      AccountTransfer(
        id: (json['id'] ?? '').toString(),
        fromAccount: (json['fromAccount'] ?? 'MAE').toString(),
        toAccount: (json['toAccount'] ?? 'TNG eWallet').toString(),
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        date: DateTime.tryParse((json['date'] ?? '').toString()) ??
            DateTime.now(),
        notes: json['notes']?.toString(),
      );
}

class InvestmentHolding {
  final String id;
  final String broker;
  final String symbol;
  final String name;
  final double shares;
  final double avgCost;
  final String currency;
  final double? lastClosePrice;
  final double? previousClosePrice;
  final DateTime? lastSyncedAt;

  const InvestmentHolding({
    required this.id,
    this.broker = 'Moomoo',
    required this.symbol,
    required this.name,
    required this.shares,
    required this.avgCost,
    this.currency = 'USD',
    this.lastClosePrice,
    this.previousClosePrice,
    this.lastSyncedAt,
  });

  double get effectivePrice => lastClosePrice ?? avgCost;
  double get costBasis => shares * avgCost;
  double get marketValue => shares * effectivePrice;
  double get unrealizedPnL => marketValue - costBasis;
  double get unrealizedPnLPercent =>
      costBasis > 0 ? (unrealizedPnL / costBasis) * 100.0 : 0.0;
  double get dailyChange => previousClosePrice != null
      ? (effectivePrice - previousClosePrice!) * shares
      : 0.0;

  InvestmentHolding copyWith({
    String? id,
    String? broker,
    String? symbol,
    String? name,
    double? shares,
    double? avgCost,
    String? currency,
    double? lastClosePrice,
    double? previousClosePrice,
    DateTime? lastSyncedAt,
  }) {
    return InvestmentHolding(
      id: id ?? this.id,
      broker: broker ?? this.broker,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      shares: shares ?? this.shares,
      avgCost: avgCost ?? this.avgCost,
      currency: currency ?? this.currency,
      lastClosePrice: lastClosePrice ?? this.lastClosePrice,
      previousClosePrice: previousClosePrice ?? this.previousClosePrice,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'broker': broker,
        'symbol': symbol,
        'name': name,
        'shares': shares,
        'avgCost': avgCost,
        'currency': currency,
        'lastClosePrice': lastClosePrice,
        'previousClosePrice': previousClosePrice,
        'lastSyncedAt': lastSyncedAt?.toIso8601String(),
      };

  factory InvestmentHolding.fromJson(Map<String, dynamic> json) =>
      InvestmentHolding(
        id: (json['id'] ?? '').toString(),
        broker: (json['broker'] ?? 'Moomoo').toString(),
        symbol: (json['symbol'] ?? '').toString().toUpperCase(),
        name: (json['name'] ?? '').toString(),
        shares: (json['shares'] as num?)?.toDouble() ?? 0.0,
        avgCost: (json['avgCost'] as num?)?.toDouble() ?? 0.0,
        currency: (json['currency'] ?? 'USD').toString().toUpperCase(),
        lastClosePrice: (json['lastClosePrice'] as num?)?.toDouble(),
        previousClosePrice: (json['previousClosePrice'] as num?)?.toDouble(),
        lastSyncedAt: json['lastSyncedAt'] != null
            ? DateTime.tryParse(json['lastSyncedAt'].toString())
            : null,
      );
}

class AdjustedExpenseSummary {
  final double rawExpense;
  final double tripExcludedAmount;
  final double reimbursementRecoveredAmount;
  final double adjustedPersonalExpense;
  final Map<String, double> tripTotalSpend;

  const AdjustedExpenseSummary({
    required this.rawExpense,
    required this.tripExcludedAmount,
    required this.reimbursementRecoveredAmount,
    required this.adjustedPersonalExpense,
    required this.tripTotalSpend,
  });
}

class AccountBalanceSummary {
  final String accountName;
  final double openingBalance;
  final double inflow;
  final double outflow;
  final double transfersIn;
  final double transfersOut;
  final double reimbursementsIn;

  const AccountBalanceSummary({
    required this.accountName,
    required this.openingBalance,
    required this.inflow,
    required this.outflow,
    required this.transfersIn,
    required this.transfersOut,
    required this.reimbursementsIn,
  });

  double get computedBalance =>
      openingBalance +
      inflow -
      outflow +
      transfersIn -
      transfersOut +
      reimbursementsIn;
}

class ReconciliationClue {
  final String confidence; // 'high' | 'medium' | 'low'
  final String category;
  final String title;
  final String detail;

  const ReconciliationClue({
    required this.confidence,
    required this.category,
    required this.title,
    required this.detail,
  });

  factory ReconciliationClue.fromJson(Map<String, dynamic> json) =>
      ReconciliationClue(
        confidence: (json['confidence'] ?? 'low').toString(),
        category: (json['category'] ?? 'general').toString(),
        title: (json['title'] ?? 'Check entry').toString(),
        detail: (json['detail'] ?? '').toString(),
      );
}

class ReconciliationResult {
  final String accountName;
  final double ledgerBalance;
  final double actualBalance;
  final double discrepancy;
  final bool matched;
  final String summary;
  final String engine;
  final List<ReconciliationClue> clues;
  final String disclaimer;

  const ReconciliationResult({
    required this.accountName,
    required this.ledgerBalance,
    required this.actualBalance,
    required this.discrepancy,
    required this.matched,
    required this.summary,
    required this.engine,
    required this.clues,
    required this.disclaimer,
  });
}

class PortfolioSummary {
  final double totalMarketValueMyr;
  final double totalCostMyr;
  final double totalUnrealizedPnLMyr;
  final double totalDailyChangeMyr;

  const PortfolioSummary({
    required this.totalMarketValueMyr,
    required this.totalCostMyr,
    required this.totalUnrealizedPnLMyr,
    required this.totalDailyChangeMyr,
  });

  double get returnPercent =>
      totalCostMyr > 0 ? (totalUnrealizedPnLMyr / totalCostMyr) * 100.0 : 0.0;
}

class SmartLedgerCalculator {
  static const List<String> defaultAccounts = [
    'Cash',
    'MAE',
    'Maybank',
    'TNG eWallet',
    'ShopeePay',
    'Wise',
    'Moomoo Cash',
  ];

  static const String reconciliationDisclaimer =
      'AI reconciliation clues are probabilistic estimates based on your FinWise records and may not be exact. Always verify against your official MAE / TNG / bank statement.';

  static double _round2(double v) => (v * 100).roundToDouble() / 100;

  static AdjustedExpenseSummary computeAdjustedMonthlyExpense({
    required Iterable<TransactionRecord> transactions,
    required DateTime month,
    required List<SmartTrip> trips,
    required List<ReimbursementOffset> offsets,
    bool excludeTrips = true,
    bool applyReimbursements = true,
  }) {
    final excludedTxIds = <String>{};
    if (excludeTrips) {
      for (final trip in trips) {
        if (trip.excludeFromMonthlyBudget) {
          excludedTxIds.addAll(trip.transactionIds);
        }
      }
    }

    final txAmountById = <String, double>{};
    double rawExpense = 0.0;
    double tripExcludedAmount = 0.0;

    final monthExpenseIds = <String>{};
    for (final tx in transactions) {
      if (!tx.isExpense || !tx.amount.isFinite || tx.amount <= 0) continue;
      txAmountById[tx.id] = tx.amount;

      if (tx.date.year == month.year && tx.date.month == month.month) {
        rawExpense += tx.amount;
        monthExpenseIds.add(tx.id);
        if (excludedTxIds.contains(tx.id)) {
          tripExcludedAmount += tx.amount;
        }
      }
    }

    double reimbursementRecovered = 0.0;
    if (applyReimbursements) {
      for (final offset in offsets) {
        if (offset.totalRecovered <= 0) continue;
        final linkedId = offset.transactionId;
        if (linkedId != null && linkedId.isNotEmpty) {
          // Avoid double-subtracting if transaction is already excluded by a trip
          if (excludedTxIds.contains(linkedId)) continue;
          if (!monthExpenseIds.contains(linkedId)) continue;
          final maxSub = txAmountById[linkedId] ?? offset.paidAmount;
          reimbursementRecovered += offset.totalRecovered.clamp(0.0, maxSub);
        } else {
          // Standalone offset created in this month
          if (offset.createdAt.year == month.year &&
              offset.createdAt.month == month.month) {
            reimbursementRecovered +=
                offset.totalRecovered.clamp(0.0, offset.paidAmount);
          }
        }
      }
    }

    final tripTotals = <String, double>{};
    for (final trip in trips) {
      double sum = 0.0;
      for (final txId in trip.transactionIds.toSet()) {
        sum += txAmountById[txId] ?? 0.0;
      }
      tripTotals[trip.id] = _round2(sum);
    }

    final adjusted = (rawExpense - tripExcludedAmount - reimbursementRecovered)
        .clamp(0.0, double.infinity);

    return AdjustedExpenseSummary(
      rawExpense: _round2(rawExpense),
      tripExcludedAmount: _round2(tripExcludedAmount),
      reimbursementRecoveredAmount: _round2(reimbursementRecovered),
      adjustedPersonalExpense: _round2(adjusted),
      tripTotalSpend: tripTotals,
    );
  }

  static List<AccountBalanceSummary> computeAccountBalances({
    required Iterable<TransactionRecord> transactions,
    required List<AccountTransfer> transfers,
    required List<ReimbursementOffset> offsets,
    required Map<String, double> openingBalances,
  }) {
    final accountSet = <String>{...defaultAccounts, ...openingBalances.keys};
    for (final tx in transactions) {
      final name = (tx.accountName ?? '').trim();
      if (name.isNotEmpty) accountSet.add(name);
    }
    for (final tr in transfers) {
      if (tr.fromAccount.trim().isNotEmpty) accountSet.add(tr.fromAccount.trim());
      if (tr.toAccount.trim().isNotEmpty) accountSet.add(tr.toAccount.trim());
    }
    for (final offset in offsets) {
      for (final entry in offset.entries) {
        if (entry.accountName.trim().isNotEmpty) {
          accountSet.add(entry.accountName.trim());
        }
      }
    }

    final inflowMap = <String, double>{};
    final outflowMap = <String, double>{};
    final trInMap = <String, double>{};
    final trOutMap = <String, double>{};
    final reimInMap = <String, double>{};

    for (final tx in transactions) {
      if (!tx.amount.isFinite || tx.amount <= 0) continue;
      final acc = (tx.accountName ?? '').trim().isEmpty
          ? 'Cash'
          : tx.accountName!.trim();
      if (tx.isIncome) {
        inflowMap[acc] = (inflowMap[acc] ?? 0.0) + tx.amount;
      } else {
        outflowMap[acc] = (outflowMap[acc] ?? 0.0) + tx.amount;
      }
    }

    for (final tr in transfers) {
      if (!tr.amount.isFinite || tr.amount <= 0) continue;
      trOutMap[tr.fromAccount.trim()] =
          (trOutMap[tr.fromAccount.trim()] ?? 0.0) + tr.amount;
      trInMap[tr.toAccount.trim()] =
          (trInMap[tr.toAccount.trim()] ?? 0.0) + tr.amount;
    }

    for (final offset in offsets) {
      for (final entry in offset.entries) {
        if (!entry.amount.isFinite || entry.amount <= 0) continue;
        final acc = entry.accountName.trim();
        reimInMap[acc] = (reimInMap[acc] ?? 0.0) + entry.amount;
      }
    }

    return accountSet
        .map(
          (acc) => AccountBalanceSummary(
            accountName: acc,
            openingBalance: _round2(openingBalances[acc] ?? 0.0),
            inflow: _round2(inflowMap[acc] ?? 0.0),
            outflow: _round2(outflowMap[acc] ?? 0.0),
            transfersIn: _round2(trInMap[acc] ?? 0.0),
            transfersOut: _round2(trOutMap[acc] ?? 0.0),
            reimbursementsIn: _round2(reimInMap[acc] ?? 0.0),
          ),
        )
        .toList();
  }

  static ReconciliationResult detectReconciliationClues({
    required String accountName,
    required double ledgerBalance,
    required double actualBalance,
    required Iterable<TransactionRecord> transactions,
    required List<AccountTransfer> transfers,
    required List<ReimbursementOffset> offsets,
    String currency = 'RM',
  }) {
    final discrepancy = _round2(actualBalance - ledgerBalance);
    final absDiff = discrepancy.abs();
    if (absDiff < 0.01) {
      return ReconciliationResult(
        accountName: accountName,
        ledgerBalance: _round2(ledgerBalance),
        actualBalance: _round2(actualBalance),
        discrepancy: 0,
        matched: true,
        summary:
            '$accountName matches your FinWise ledger (${currency} ${_round2(actualBalance).toStringAsFixed(2)}).',
        engine: 'deterministic-reconciler',
        clues: [
          ReconciliationClue(
            confidence: 'high',
            category: 'balanced',
            title: 'Account balance matches FinWise',
            detail: 'No missing transfers or paybacks detected.',
          ),
        ],
        disclaimer: reconciliationDisclaimer,
      );
    }

    final clues = <ReconciliationClue>[];
    final acctLower = accountName.trim().toLowerCase();

    for (final offset in offsets) {
      final pending = offset.pendingRecovery;
      if (pending > 0 && (pending - absDiff).abs() <= 0.05) {
        clues.add(
          ReconciliationClue(
            confidence: 'high',
            category: 'reimbursement',
            title: discrepancy > 0
                ? 'Possible unrecorded payback: ${offset.transactionTitle}'
                : 'Check payback entry: ${offset.transactionTitle}',
            detail: discrepancy > 0
                ? 'Real balance is higher by $currency ${absDiff.toStringAsFixed(2)}, matching the pending payback on "${offset.transactionTitle}".'
                : 'Real balance is lower by $currency ${absDiff.toStringAsFixed(2)}, matching "${offset.transactionTitle}". Verify if a payback was logged early.',
          ),
        );
      }
    }

    for (final tx in transactions) {
      final txAcc = (tx.accountName ?? '').trim().toLowerCase();
      if ((tx.amount - absDiff).abs() <= 0.05 &&
          (txAcc.isEmpty || txAcc == acctLower)) {
        clues.add(
          ReconciliationClue(
            confidence: 'medium',
            category: 'transaction_match',
            title: 'Exact amount match: ${tx.title}',
            detail:
                'Recorded amount $currency ${tx.amount.toStringAsFixed(2)} matches the difference. Check if duplicated or missed.',
          ),
        );
      }
    }

    for (final tr in transfers) {
      final matchesAccount =
          tr.fromAccount.trim().toLowerCase() == acctLower ||
              tr.toAccount.trim().toLowerCase() == acctLower;
      if (matchesAccount && (tr.amount - absDiff).abs() <= 0.05) {
        clues.add(
          ReconciliationClue(
            confidence: 'medium',
            category: 'transfer_match',
            title: 'Check transfer: ${tr.fromAccount} → ${tr.toAccount}',
            detail:
                'Transfer of $currency ${tr.amount.toStringAsFixed(2)} matches the difference. Check direction or duplicates.',
          ),
        );
      }
    }

    clues.add(
      ReconciliationClue(
        confidence: 'low',
        category: 'general',
        title: discrepancy > 0
            ? 'Possible unrecorded top-up or refund'
            : 'Possible unrecorded small expense or fee',
        detail:
            'Real $accountName balance differs by ${discrepancy >= 0 ? '+' : '-'}$currency ${absDiff.toStringAsFixed(2)}. Check bank/e-wallet statement.',
      ),
    );

    return ReconciliationResult(
      accountName: accountName,
      ledgerBalance: _round2(ledgerBalance),
      actualBalance: _round2(actualBalance),
      discrepancy: discrepancy,
      matched: false,
      summary:
          'Found a ${discrepancy >= 0 ? '+' : '-'}$currency ${absDiff.toStringAsFixed(2)} difference on $accountName. Top clue: ${clues.first.title}.',
      engine: 'deterministic-reconciler',
      clues: clues.take(6).toList(),
      disclaimer: reconciliationDisclaimer,
    );
  }

  static PortfolioSummary computePortfolioSummary({
    required List<InvestmentHolding> holdings,
    double usdToMyrRate = 4.45,
  }) {
    final safeFx = usdToMyrRate.isFinite && usdToMyrRate > 0 ? usdToMyrRate : 4.45;
    double valueMyr = 0.0;
    double costMyr = 0.0;
    double dailyMyr = 0.0;

    for (final h in holdings) {
      final multiplier = h.currency.toUpperCase() == 'USD' ? safeFx : 1.0;
      valueMyr += h.marketValue * multiplier;
      costMyr += h.costBasis * multiplier;
      dailyMyr += h.dailyChange * multiplier;
    }

    return PortfolioSummary(
      totalMarketValueMyr: _round2(valueMyr),
      totalCostMyr: _round2(costMyr),
      totalUnrealizedPnLMyr: _round2(valueMyr - costMyr),
      totalDailyChangeMyr: _round2(dailyMyr),
    );
  }
}
