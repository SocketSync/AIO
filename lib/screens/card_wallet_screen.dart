import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/wallet_card.dart';
import '../theme/app_theme.dart';

/// ArkFlow-style Digital Card Wallet Screen (Phase 1 MVP).
///
/// Features:
/// - Realistic 1.586:1 ISO credit card proportions
/// - Stacked Wallet View (interactive tap/swipe deck) & Card Wall Grid View
/// - Shared credit limit grouping (limit counted once per bank pool; balances summed)
/// - Dynamic billing cycles with due-date reminder suppression when balance <= 0
/// - Clean Phase 2 placeholders (Card OCR Scan & DIY Card Studio export)
class CardWalletScreen extends StatefulWidget {
  const CardWalletScreen({super.key});

  @override
  State<CardWalletScreen> createState() => _CardWalletScreenState();
}

class _CardWalletScreenState extends State<CardWalletScreen> {
  static const List<String> _malaysianBanks = [
    'Maybank',
    'CIMB Bank',
    'Public Bank',
    'RHB Bank',
    'Hong Leong Bank',
    'AmBank',
    'Alliance Bank',
    'HSBC Bank Malaysia',
    'UOB Malaysia',
    'OCBC Bank',
    'Standard Chartered Malaysia',
    'Bank Islam',
    'GXBank',
    'AEON Bank',
    'Boost Bank',
  ];

  final NumberFormat _rmFormat =
      NumberFormat.currency(locale: 'en_MY', symbol: 'RM ', decimalDigits: 2);

  late List<WalletCard> _cards;
  bool _isStackedView = true;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    // Always start clean with 0 cards (RM 0.00) — no hardcoded mock cards
    _cards = <WalletCard>[];
  }

  void _cycleCard(int delta) {
    if (_cards.length <= 1) return;
    setState(() {
      _activeIndex = (_activeIndex + delta + _cards.length) % _cards.length;
    });
  }

  void _markPaidOff(String cardId) {
    setState(() {
      _cards = _cards
          .map((c) => c.id == cardId ? c.copyWith(currentBalance: 0) : c)
          .toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Marked Paid Off — due reminder hidden.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showPhase2Dialog(String title, String description, IconData icon) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 16))),
          ],
        ),
        content: Text(
          '$description\n\nPlanned for Phase 2 — extension hooks are ready without changing your saved cards.',
          style: const TextStyle(fontSize: 13, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _openCardEditor({WalletCard? existing}) {
    final bankCtrl = ValueNotifier<String>(existing?.bankName ?? 'Maybank');
    final typeCtrl = ValueNotifier<String>(existing?.cardType ?? 'credit');
    final skinCtrl =
        ValueNotifier<String>(existing?.skinId ?? CardSkin.presets.first.id);
    final nickCtrl = TextEditingController(text: existing?.nickname ?? '');
    final last4Ctrl = TextEditingController(text: existing?.last4 ?? '4821');
    final limitCtrl = TextEditingController(
      text: (existing?.creditLimit ?? 10000).toStringAsFixed(0),
    );
    final balCtrl = TextEditingController(
      text: (existing?.currentBalance ?? 0).toStringAsFixed(2),
    );
    final stmtCtrl =
        TextEditingController(text: (existing?.statementDay ?? 15).toString());
    final dueCtrl =
        TextEditingController(text: (existing?.dueDay ?? 5).toString());
    final feeCtrl = TextEditingController(
      text: (existing?.annualFee ?? 0).toStringAsFixed(0),
    );
    final groupCtrl = TextEditingController(
      text: existing?.sharedLimitGroupName ?? '',
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'Add Card to Wallet' : 'Edit Card Details',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<String>(
                  valueListenable: bankCtrl,
                  builder: (_, val, __) => DropdownButtonFormField<String>(
                    value: _malaysianBanks.contains(val)
                        ? val
                        : _malaysianBanks.first,
                    decoration: const InputDecoration(
                      labelText: 'Bank / Issuer',
                      border: OutlineInputBorder(),
                    ),
                    items: _malaysianBanks
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) bankCtrl.value = v;
                    },
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nickCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Card Nickname',
                    hintText: 'e.g. Maybank 2 Gold Amex',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ValueListenableBuilder<String>(
                        valueListenable: typeCtrl,
                        builder: (_, val, __) =>
                            DropdownButtonFormField<String>(
                          value: val,
                          decoration: const InputDecoration(
                            labelText: 'Type',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'credit', child: Text('Credit')),
                            DropdownMenuItem(
                                value: 'debit', child: Text('Debit')),
                            DropdownMenuItem(
                                value: 'prepaid', child: Text('Prepaid')),
                          ],
                          onChanged: (v) {
                            if (v != null) typeCtrl.value = v;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: last4Ctrl,
                        maxLength: 4,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Last 4 Digits',
                          counterText: '',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ValueListenableBuilder<String>(
                  valueListenable: skinCtrl,
                  builder: (_, selected, __) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CardSkin.presets.map((s) {
                      final isSel = s.id == selected;
                      return GestureDetector(
                        onTap: () => skinCtrl.value = s.id,
                        child: Container(
                          width: 48,
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: s.gradientColors),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSel
                                  ? AppColors.primary
                                  : Colors.transparent,
                              width: 2.2,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<String>(
                  valueListenable: typeCtrl,
                  builder: (_, typeVal, __) {
                    if (typeVal != 'credit') return const SizedBox.shrink();
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: limitCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Credit Limit (RM)',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: balCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Current Debt (RM)',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: stmtCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Stmt Day',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: dueCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Due Day',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: feeCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Annual Fee',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: groupCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Shared Credit Limit Pool (Optional)',
                            hintText: 'e.g. Maybank Shared Limit',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    );
                  },
                ),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Perks & Notes',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final groupName = groupCtrl.text.trim();
                      final groupId = groupName.isEmpty
                          ? null
                          : 'grp_${groupName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';
                      final updated = WalletCard(
                        id: existing?.id ??
                            'card_${DateTime.now().millisecondsSinceEpoch}',
                        bankName: bankCtrl.value,
                        nickname: nickCtrl.text.trim().isEmpty
                            ? '${bankCtrl.value} Card'
                            : nickCtrl.text.trim(),
                        cardType: typeCtrl.value,
                        network: existing?.network ?? 'Visa',
                        last4: last4Ctrl.text.trim().padLeft(4, '0'),
                        skinId: skinCtrl.value,
                        creditLimit: double.tryParse(limitCtrl.text) ?? 0,
                        currentBalance: double.tryParse(balCtrl.text) ?? 0,
                        statementDay:
                            (int.tryParse(stmtCtrl.text) ?? 15).clamp(1, 31),
                        dueDay: (int.tryParse(dueCtrl.text) ?? 5).clamp(1, 31),
                        annualFee: double.tryParse(feeCtrl.text) ?? 0,
                        sharedLimitGroupId:
                            typeCtrl.value == 'credit' ? groupId : null,
                        sharedLimitGroupName: typeCtrl.value == 'credit' &&
                                groupName.isNotEmpty
                            ? groupName
                            : null,
                        notes: notesCtrl.text.trim(),
                      );
                      setState(() {
                        if (existing != null) {
                          _cards = _cards
                              .map((c) => c.id == existing.id ? updated : c)
                              .toList();
                        } else {
                          _cards.add(updated);
                          _activeIndex = _cards.length - 1;
                        }
                      });
                      Navigator.of(sheetCtx).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Save Card'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardFace(WalletCard card, WalletPortfolioMetrics metrics,
      {bool peekOnly = false}) {
    final skin = CardSkin.byId(card.skinId);
    final cycle = card.computeBillingCycle();
    final pool = card.sharedLimitGroupId != null
        ? metrics.sharedPools[card.sharedLimitGroupId!]
        : null;
    final effectiveLimit = pool?.limit ?? card.creditLimit;

    return AspectRatio(
      aspectRatio: 1.586,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: skin.gradientColors.first,
            gradient: LinearGradient(
              colors: skin.gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: skin.accentColor.withValues(alpha: 0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.nickname,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          card.bankName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFE2E8F0),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (card.isCredit)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: cycle.showDueReminder
                            ? Colors.amber
                            : const Color(0xFF047857),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        cycle.showDueReminder
                            ? cycle.reminderLabel
                            : 'Paid Off',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: cycle.showDueReminder
                              ? const Color(0xFF0F172A)
                              : Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              if (!peekOnly) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.memory_rounded,
                        color: skin.accentColor, size: 24),
                    Text(
                      '•••• ${card.last4}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'monospace',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.2,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card.isCredit
                                ? (pool != null && pool.cardCount > 1
                                    ? 'Shared Pool (${pool.cardCount} cards)'
                                    : 'Current Debt / Limit')
                                : 'Linked Account',
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            card.isCredit
                                ? '${_rmFormat.format(card.currentBalance)} / ${_rmFormat.format(effectiveLimit)}'
                                : card.bankName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      card.network.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final metrics = WalletCard.aggregatePortfolio(_cards);
    if (_activeIndex >= _cards.length) _activeIndex = 0;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : AppColors.surface,
      appBar: AppBar(
        title: const Text('Card Wallet',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        actions: [
          IconButton(
            tooltip: 'Card OCR Scan (Phase 2)',
            icon: const Icon(Icons.document_scanner_outlined),
            onPressed: () => _showPhase2Dialog(
              'Card OCR Scan',
              'Scan any physical bank card with your camera to auto-extract issuer, network, and last 4 digits.',
              Icons.document_scanner_outlined,
            ),
          ),
          IconButton(
            tooltip: 'DIY Card Studio (Phase 2)',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => _showPhase2Dialog(
              'DIY Card Studio',
              'Customize card artwork with personal photos, holographic finishes, and high-res PNG export.',
              Icons.palette_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Add Card',
            icon: const Icon(Icons.add_card_rounded),
            onPressed: () => _openCardEditor(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Overview Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E3A8A), Color(0xFF00236F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AVAILABLE CREDIT',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _rmFormat.format(metrics.availableCredit),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${metrics.utilizationPct}% used',
                      style: const TextStyle(
                          color: Color(0xFF6EE7B7),
                          fontSize: 13,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: metrics.utilizationPct / 100.0,
                    minHeight: 7,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF34D399)),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Limit: ${_rmFormat.format(metrics.totalLimit)}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11)),
                    Text('Debt: ${_rmFormat.format(metrics.totalUsed)}',
                        style: const TextStyle(
                            color: Color(0xFFFDE68A), fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // View Mode Toggle
          Row(
            children: [
              Expanded(
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Stacked Wallet'),
                      icon: Icon(Icons.style_outlined, size: 16),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('Card Wall'),
                      icon: Icon(Icons.grid_view_rounded, size: 16),
                    ),
                  ],
                  selected: {_isStackedView},
                  onSelectionChanged: (sel) =>
                      setState(() => _isStackedView = sel.first),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_cards.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131C31) : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark ? Colors.white12 : AppColors.borderNeutral,
                ),
              ),
              child: Column(
                children: [
                  const Icon(Icons.credit_card_rounded,
                      size: 36, color: AppColors.primary),
                  const SizedBox(height: 10),
                  const Text('No cards added yet',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () => _openCardEditor(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Your First Card'),
                  ),
                ],
              ),
            )
          else if (_isStackedView) ...[
            GestureDetector(
              onVerticalDragEnd: (details) {
                final vy = details.primaryVelocity ?? 0;
                if (vy < -140) _cycleCard(1);
                if (vy > 140) _cycleCard(-1);
              },
              child: Stack(
                children: [
                  for (int i = 0; i < _cards.length; i++)
                    if (i != _activeIndex)
                      Padding(
                        padding: EdgeInsets.only(top: (i * 52).toDouble()),
                        child: GestureDetector(
                          onTap: () => setState(() => _activeIndex = i),
                          child: _buildCardFace(_cards[i], metrics,
                              peekOnly: true),
                        ),
                      ),
                  Padding(
                    padding: EdgeInsets.only(
                      top: ((_cards.length - 1) * 52).toDouble(),
                    ),
                    child: _buildCardFace(_cards[_activeIndex], metrics),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Active Card Quick Actions
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131C31) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.white12 : AppColors.borderNeutral,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _cards[_activeIndex].nickname,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            _openCardEditor(existing: _cards[_activeIndex]),
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('Edit'),
                      ),
                    ],
                  ),
                  if (_cards[_activeIndex].isCredit &&
                      _cards[_activeIndex].currentBalance > 0)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _markPaidOff(_cards[_activeIndex].id),
                        icon: const Icon(Icons.task_alt_rounded, size: 16),
                        label: const Text('Mark Paid Off (RM 0)'),
                      ),
                    ),
                  if (_cards[_activeIndex].notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      _cards[_activeIndex].notes,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white70 : AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ] else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _cards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                mainAxisSpacing: 12,
                childAspectRatio: 1.586,
              ),
              itemBuilder: (_, idx) => GestureDetector(
                onTap: () => setState(() {
                  _activeIndex = idx;
                  _isStackedView = true;
                }),
                child: _buildCardFace(_cards[idx], metrics),
              ),
            ),
        ],
      ),
    );
  }
}
