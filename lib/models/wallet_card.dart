import 'package:flutter/material.dart';

/// Curated gradient card skin for the ArkFlow-style Digital Card Wallet.
class CardSkin {
  final String id;
  final String name;
  final List<Color> gradientColors;
  final Color accentColor;

  const CardSkin({
    required this.id,
    required this.name,
    required this.gradientColors,
    required this.accentColor,
  });

  static const List<CardSkin> presets = [
    CardSkin(
      id: 'obsidian-gold',
      name: 'Obsidian Gold',
      gradientColors: [Color(0xFF111827), Color(0xFF1F2937), Color(0xFF785A28)],
      accentColor: Color(0xFFFCD34D),
    ),
    CardSkin(
      id: 'midnight-sapphire',
      name: 'Midnight Sapphire',
      gradientColors: [Color(0xFF0B2559), Color(0xFF1E3A8A), Color(0xFF1D4ED8)],
      accentColor: Color(0xFF93C5FD),
    ),
    CardSkin(
      id: 'crimson-reserve',
      name: 'Crimson Reserve',
      gradientColors: [Color(0xFF7F1D1D), Color(0xFFB91C1C), Color(0xFFDC2626)],
      accentColor: Color(0xFFFCA5A5),
    ),
    CardSkin(
      id: 'emerald-wealth',
      name: 'Emerald Wealth',
      gradientColors: [Color(0xFF064E3B), Color(0xFF047857), Color(0xFF0D9488)],
      accentColor: Color(0xFF6EE7B7),
    ),
    CardSkin(
      id: 'titanium-silver',
      name: 'Titanium Silver',
      gradientColors: [Color(0xFF334155), Color(0xFF64748B), Color(0xFF94A3B8)],
      accentColor: Color(0xFFF8FAFC),
    ),
    CardSkin(
      id: 'royal-amethyst',
      name: 'Royal Amethyst',
      gradientColors: [Color(0xFF3B0764), Color(0xFF6D28D9), Color(0xFF7C3AED)],
      accentColor: Color(0xFFDDD6FE),
    ),
  ];

  static CardSkin byId(String id) {
    return presets.firstWhere((s) => s.id == id, orElse: () => presets.first);
  }
}

/// Billing cycle dates & smart reminder metadata for a credit card.
class CardBillingCycle {
  final bool isCredit;
  final bool showDueReminder;
  final bool isPaidOff;
  final DateTime? nextStatementDate;
  final DateTime? nextDueDate;
  final int? daysUntilDue;
  final String reminderLabel;

  const CardBillingCycle({
    required this.isCredit,
    required this.showDueReminder,
    required this.isPaidOff,
    this.nextStatementDate,
    this.nextDueDate,
    this.daysUntilDue,
    this.reminderLabel = '',
  });
}

/// Shared credit limit pool aggregation (limit counted once; balances summed).
class SharedLimitPoolSummary {
  final String groupId;
  final String groupName;
  final double limit;
  final double used;
  final int cardCount;

  const SharedLimitPoolSummary({
    required this.groupId,
    required this.groupName,
    required this.limit,
    required this.used,
    required this.cardCount,
  });

  double get available => (limit - used).clamp(0, double.infinity);
  int get utilizationPct =>
      limit > 0 ? ((used / limit) * 100).round().clamp(0, 100) : 0;
}

/// Phase 1 MVP Digital Wallet Card model with shared limit grouping and cycle fields.
class WalletCard {
  final String id;
  final String bankName;
  final String nickname;
  final String cardType; // 'credit' | 'debit' | 'prepaid'
  final String network;
  final String last4;
  final String skinId;
  final double creditLimit;
  final double currentBalance;
  final int statementDay;
  final int dueDay;
  final double annualFee;
  final String? sharedLimitGroupId;
  final String? sharedLimitGroupName;
  final String notes;

  const WalletCard({
    required this.id,
    required this.bankName,
    required this.nickname,
    this.cardType = 'credit',
    this.network = 'Visa',
    required this.last4,
    this.skinId = 'midnight-sapphire',
    this.creditLimit = 0,
    this.currentBalance = 0,
    this.statementDay = 15,
    this.dueDay = 5,
    this.annualFee = 0,
    this.sharedLimitGroupId,
    this.sharedLimitGroupName,
    this.notes = '',
  });

  bool get isCredit => cardType == 'credit';

  WalletCard copyWith({
    String? bankName,
    String? nickname,
    String? cardType,
    String? network,
    String? last4,
    String? skinId,
    double? creditLimit,
    double? currentBalance,
    int? statementDay,
    int? dueDay,
    double? annualFee,
    String? sharedLimitGroupId,
    String? sharedLimitGroupName,
    String? notes,
  }) {
    return WalletCard(
      id: id,
      bankName: bankName ?? this.bankName,
      nickname: nickname ?? this.nickname,
      cardType: cardType ?? this.cardType,
      network: network ?? this.network,
      last4: last4 ?? this.last4,
      skinId: skinId ?? this.skinId,
      creditLimit: creditLimit ?? this.creditLimit,
      currentBalance: currentBalance ?? this.currentBalance,
      statementDay: statementDay ?? this.statementDay,
      dueDay: dueDay ?? this.dueDay,
      annualFee: annualFee ?? this.annualFee,
      sharedLimitGroupId: sharedLimitGroupId ?? this.sharedLimitGroupId,
      sharedLimitGroupName: sharedLimitGroupName ?? this.sharedLimitGroupName,
      notes: notes ?? this.notes,
    );
  }

  /// Dynamically computes next statement/due dates and suppresses reminders when paid off (<= 0).
  CardBillingCycle computeBillingCycle([DateTime? reference]) {
    if (!isCredit) {
      return const CardBillingCycle(
        isCredit: false,
        showDueReminder: false,
        isPaidOff: true,
      );
    }

    final now = reference ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextStmt = _nextOccurrence(statementDay.clamp(1, 31), today);
    final nextDue = _nextOccurrence(dueDay.clamp(1, 31), today);
    final daysUntilDue = nextDue.difference(today).inDays;
    final isPaidOff = currentBalance <= 0;
    final showReminder = !isPaidOff;

    String label = '';
    if (showReminder) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final shortDate = '${months[nextDue.month - 1]} ${nextDue.day}';
      label = daysUntilDue == 0
          ? 'Due today · $shortDate'
          : 'Due in ${daysUntilDue}d · $shortDate';
    }

    return CardBillingCycle(
      isCredit: true,
      showDueReminder: showReminder,
      isPaidOff: isPaidOff,
      nextStatementDate: nextStmt,
      nextDueDate: nextDue,
      daysUntilDue: daysUntilDue,
      reminderLabel: label,
    );
  }

  static DateTime _nextOccurrence(int dayOfMonth, DateTime today) {
    DateTime clamped(int y, int m, int d) {
      final lastDay = DateTime(y, m + 1, 0).day;
      return DateTime(y, m, d > lastDay ? lastDay : d);
    }

    final thisMonth = clamped(today.year, today.month, dayOfMonth);
    if (!thisMonth.isBefore(today)) return thisMonth;
    return clamped(today.year, today.month + 1, dayOfMonth);
  }

  /// Aggregates portfolio metrics counting shared limit pools once while summing balances.
  static WalletPortfolioMetrics aggregatePortfolio(List<WalletCard> cards) {
    final Map<String, List<WalletCard>> grouped = {};
    double totalLimit = 0;
    double totalUsed = 0;
    int dueCount = 0;

    for (final c in cards.where((c) => c.isCredit)) {
      totalUsed += c.currentBalance;
      if (c.computeBillingCycle().showDueReminder) {
        dueCount++;
      }
      final gid = c.sharedLimitGroupId?.trim() ?? '';
      if (gid.isNotEmpty) {
        grouped.putIfAbsent(gid, () => []).add(c);
      } else {
        totalLimit += c.creditLimit;
      }
    }

    final Map<String, SharedLimitPoolSummary> poolMap = {};
    for (final entry in grouped.entries) {
      double poolLimit = 0;
      double poolUsed = 0;
      for (final c in entry.value) {
        if (c.creditLimit > poolLimit) poolLimit = c.creditLimit;
        poolUsed += c.currentBalance;
      }
      totalLimit += poolLimit;
      poolMap[entry.key] = SharedLimitPoolSummary(
        groupId: entry.key,
        groupName: entry.value.first.sharedLimitGroupName?.isNotEmpty == true
            ? entry.value.first.sharedLimitGroupName!
            : '${entry.value.first.bankName} Shared Limit',
        limit: poolLimit,
        used: poolUsed,
        cardCount: entry.value.length,
      );
    }

    final available = (totalLimit - totalUsed).clamp(0.0, double.infinity);
    final utilPct = totalLimit > 0
        ? ((totalUsed / totalLimit) * 100).round().clamp(0, 100)
        : 0;

    return WalletPortfolioMetrics(
      totalLimit: totalLimit,
      totalUsed: totalUsed,
      availableCredit: available,
      utilizationPct: utilPct,
      dueReminderCount: dueCount,
      sharedPools: poolMap,
    );
  }

  static List<WalletCard> demoSeedCards() => const [
        WalletCard(
          id: 'card_demo_mbb_amex',
          bankName: 'Maybank',
          nickname: 'Maybank 2 Gold Amex',
          cardType: 'credit',
          network: 'Amex',
          last4: '4821',
          skinId: 'obsidian-gold',
          creditLimit: 12000,
          currentBalance: 1420.50,
          statementDay: 15,
          dueDay: 5,
          annualFee: 0,
          sharedLimitGroupId: 'grp_maybank_pool',
          sharedLimitGroupName: 'Maybank Shared Limit',
          notes: '5% weekend cashback on dining & groceries.',
        ),
        WalletCard(
          id: 'card_demo_mbb_visa',
          bankName: 'Maybank',
          nickname: 'Maybank Visa Signature',
          cardType: 'credit',
          network: 'Visa',
          last4: '9034',
          skinId: 'midnight-sapphire',
          creditLimit: 12000,
          currentBalance: 680.00,
          statementDay: 15,
          dueDay: 5,
          annualFee: 550,
          sharedLimitGroupId: 'grp_maybank_pool',
          sharedLimitGroupName: 'Maybank Shared Limit',
          notes: '5% petrol & groceries cashback.',
        ),
        WalletCard(
          id: 'card_demo_cimb_plat',
          bankName: 'CIMB Bank',
          nickname: 'CIMB Cash Rebate Platinum',
          cardType: 'credit',
          network: 'Mastercard',
          last4: '3319',
          skinId: 'crimson-reserve',
          creditLimit: 8000,
          currentBalance: 0,
          statementDay: 20,
          dueDay: 10,
          annualFee: 0,
          notes: 'Paid off — due reminder automatically suppressed.',
        ),
        WalletCard(
          id: 'card_demo_gx_debit',
          bankName: 'GXBank',
          nickname: 'GX Card',
          cardType: 'debit',
          network: 'Mastercard',
          last4: '7712',
          skinId: 'royal-amethyst',
          creditLimit: 0,
          currentBalance: 0,
          notes: '1% unlimited cashback debit card.',
        ),
      ];
}

class WalletPortfolioMetrics {
  final double totalLimit;
  final double totalUsed;
  final double availableCredit;
  final int utilizationPct;
  final int dueReminderCount;
  final Map<String, SharedLimitPoolSummary> sharedPools;

  const WalletPortfolioMetrics({
    required this.totalLimit,
    required this.totalUsed,
    required this.availableCredit,
    required this.utilizationPct,
    required this.dueReminderCount,
    required this.sharedPools,
  });
}
