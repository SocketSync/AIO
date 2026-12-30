import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/finwise_extensions_models.dart';
import '../providers/finwise_extensions_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/math_expression_parser.dart';
import '../widgets/responsive_page_container.dart';

class InvestingScreen extends StatefulWidget {
  const InvestingScreen({super.key});

  @override
  State<InvestingScreen> createState() => _InvestingScreenState();
}

class _InvestingScreenState extends State<InvestingScreen> {
  String _marketFilter = 'ALL'; // ALL | MY | US
  final NumberFormat _rmFmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final ext = Provider.of<FinWiseExtensionsProvider?>(context, listen: false);
      final auth = Provider.of<AuthService?>(context, listen: false);
      final uid = auth?.currentUser?.id;
      if (ext == null) return;
      if (uid != null && uid.isNotEmpty) {
        await ext.loadForUser(uid);
      }
      if (!mounted) return;
      if (ext.holdings.isNotEmpty &&
          ext.lastSyncedSlot != getLatestMyt7pmSlot()) {
        await ext.syncInvestingQuotes(force: false);
      }
    });
  }

  String _formatCountdown() {
    final diff = getNextMyt7pmSlot().timeUntil;
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    return h > 0 ? 'in ${h}h ${m}m' : 'in ${m}m';
  }

  String _fmtPrice(double price, String currency) {
    final sym = currency.toUpperCase() == 'USD' ? '\$' : 'RM ';
    final d = price >= 100 ? 2 : (price < 10 ? 2 : 2);
    return '$sym${price.toStringAsFixed(d)}';
  }

  void _openHoldingModal({InvestmentHolding? existing}) {
    final ext = Provider.of<FinWiseExtensionsProvider>(context, listen: false);
    String market = existing?.market ?? 'MY';
    String platform = existing?.platform ?? 'Moomoo';
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final symCtrl = TextEditingController(text: existing?.symbol ?? '');
    final qtyCtrl = TextEditingController(
      text: existing != null ? existing.quantity.toString() : '',
    );
    final avgCtrl = TextEditingController(
      text: existing != null ? existing.avgCost.toString() : '',
    );
    List<PopularStock> suggestions = [];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final qtyEval = MathExpressionParser.evaluate(qtyCtrl.text, decimals: 4);
          final avgEval = MathExpressionParser.evaluate(avgCtrl.text, decimals: 4);
          final cost = (qtyEval.ok && avgEval.ok) ? qtyEval.value * avgEval.value : 0.0;
          final curr = market == 'US' ? 'USD' : 'MYR';

          void refreshSuggestions(String q) {
            final ql = q.trim().toLowerCase();
            suggestions = kPopularStocks
                .where((s) =>
                    s.market == market &&
                    (ql.isEmpty ||
                        s.name.toLowerCase().contains(ql) ||
                        s.fullName.toLowerCase().contains(ql) ||
                        s.symbol.toLowerCase().contains(ql) ||
                        s.code.toLowerCase().contains(ql)))
                .take(5)
                .toList();
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        existing == null ? 'Add Stock Holding' : 'Edit Stock Holding',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Bursa MY (MYR)'),
                          selected: market == 'MY',
                          onSelected: (_) => setModalState(() {
                            market = 'MY';
                            refreshSuggestions(nameCtrl.text);
                          }),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('US Market (USD)'),
                          selected: market == 'US',
                          onSelected: (_) => setModalState(() {
                            market = 'US';
                            refreshSuggestions(nameCtrl.text);
                          }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Stock Name / Search',
                      hintText: 'e.g. Maybank, Public Bank, NVDA, VOO',
                    ),
                    onChanged: (v) => setModalState(() => refreshSuggestions(v)),
                  ),
                  if (suggestions.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: suggestions
                          .map(
                            (s) => ActionChip(
                              label: Text('${s.name} · ${s.symbol}', style: const TextStyle(fontSize: 11)),
                              onPressed: () => setModalState(() {
                                nameCtrl.text = s.name;
                                symCtrl.text = s.symbol;
                                market = s.market;
                                suggestions = [];
                              }),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: symCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: 'Ticker Symbol',
                            hintText: market == 'MY' ? '1155.KL' : 'NVDA',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: platform,
                          decoration: const InputDecoration(labelText: 'Platform'),
                          items: const [
                            DropdownMenuItem(value: 'Moomoo', child: Text('Moomoo')),
                            DropdownMenuItem(value: 'Rakuten Trade', child: Text('Rakuten Trade')),
                            DropdownMenuItem(value: 'Maybank Trade', child: Text('Maybank Trade')),
                            DropdownMenuItem(value: 'IBKR', child: Text('IBKR')),
                            DropdownMenuItem(value: 'Webull', child: Text('Webull')),
                          ],
                          onChanged: (v) => setModalState(() => platform = v ?? 'Moomoo'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: qtyCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Shares · calc',
                            hintText: '0',
                          ),
                          onChanged: (_) => setModalState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: avgCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Avg ($curr) · calc',
                            hintText: '0.00',
                          ),
                          onChanged: (_) => setModalState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Cost', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        Text(
                          '$curr ${cost.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      final sym = normalizeStockSymbol(symCtrl.text, market: market);
                      final q = MathExpressionParser.evaluate(qtyCtrl.text, decimals: 4);
                      final a = MathExpressionParser.evaluate(avgCtrl.text, decimals: 4);
                      if (sym.isEmpty || !q.ok || q.value <= 0 || !a.ok || a.value < 0) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(content: Text('Enter valid ticker, shares, and avg price.')),
                        );
                        return;
                      }
                      if (existing == null) {
                        ext.addHolding(
                          symbol: sym,
                          name: nameCtrl.text.trim(),
                          market: market,
                          platform: platform,
                          quantity: q.value,
                          avgCost: a.value,
                        );
                      } else {
                        ext.updateHolding(
                          existing.id,
                          symbol: sym,
                          name: nameCtrl.text.trim(),
                          market: market,
                          platform: platform,
                          quantity: q.value,
                          avgCost: a.value,
                        );
                      }
                      Navigator.pop(ctx);
                      await ext.syncInvestingQuotes(force: false);
                    },
                    child: Text(existing == null ? 'Save & Sync EOD Price' : 'Save Changes'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openBuyMoreModal(InvestmentHolding holding) {
    final ext = Provider.of<FinWiseExtensionsProvider>(context, listen: false);
    final qtyCtrl = TextEditingController();
    final priceCtrl = TextEditingController(
      text: holding.lastClosePrice != null ? holding.lastClosePrice!.toString() : '',
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          final addQ = MathExpressionParser.evaluate(qtyCtrl.text, decimals: 4);
          final addP = MathExpressionParser.evaluate(priceCtrl.text, decimals: 4);
          final valid = addQ.ok && addQ.value > 0 && addP.ok && addP.value >= 0;
          final newQty = valid ? holding.quantity + addQ.value : 0.0;
          final newAvg = valid
              ? ((holding.quantity * holding.avgCost) + (addQ.value * addP.value)) / newQty
              : 0.0;

          return AlertDialog(
            title: Text('Buy More · ${holding.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: qtyCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Additional Shares'),
                  onChanged: (_) => setDlgState(() {}),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Buy Price (${holding.currency})'),
                  onChanged: (_) => setDlgState(() {}),
                ),
                const SizedBox(height: 12),
                if (valid)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.growthMintSubtle,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('New Total Shares', style: TextStyle(fontSize: 12)),
                            Text(newQty.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.w700)),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('New Avg Price', style: TextStyle(fontSize: 12)),
                            Text(
                              _fmtPrice(newAvg, holding.currency),
                              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, foregroundColor: Colors.white),
                onPressed: valid
                    ? () {
                        ext.buyMoreHolding(holding.id, addQ.value, addP.value);
                        Navigator.pop(ctx);
                      }
                    : null,
                child: const Text('Update Avg'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Investing · Moomoo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        actions: [
          IconButton(
            tooltip: 'Sync EOD Prices',
            onPressed: () => Provider.of<FinWiseExtensionsProvider>(context, listen: false)
                .syncInvestingQuotes(force: true),
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openHoldingModal(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Stock', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<FinWiseExtensionsProvider>(
        builder: (context, ext, _) {
          final summary = ext.computePortfolioSummary();
          final filtered = ext.holdings
              .where((h) => _marketFilter == 'ALL' || h.market == _marketFilter)
              .toList();

          return RefreshIndicator(
            onRefresh: () => ext.syncInvestingQuotes(force: true),
            child: ResponsivePageContainer(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Summary Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryContainer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'PORTFOLIO VALUE (EST. MYR)',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryFixedDim),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '7PM MYT · ${_formatCountdown()}',
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _rmFmt.format(summary.totalValueMyr),
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Total Cost', style: TextStyle(fontSize: 10, color: Colors.white70)),
                                  Text(_rmFmt.format(summary.totalCostMyr), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Unrealized P&L', style: TextStyle(fontSize: 10, color: Colors.white70)),
                                  Text(
                                    '${summary.totalPnlMyr >= 0 ? '+' : '−'}${_rmFmt.format(summary.totalPnlMyr.abs())} (${summary.totalPnlPct.toStringAsFixed(2)}%)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: summary.totalPnlMyr >= 0 ? AppColors.secondaryFixed : const Color(0xFFFF8A80),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'USD/MYR ${summary.usdMyr.toStringAsFixed(2)} · Synced daily at 7:00 PM MYT (isolated from daily budget)',
                          style: const TextStyle(fontSize: 10, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Market filter chips
                  Row(
                    children: [
                      for (final entry in const [('ALL', 'All'), ('MY', 'MY Bursa'), ('US', 'US Market')])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(entry.$2),
                            selected: _marketFilter == entry.$1,
                            onSelected: (_) => setState(() => _marketFilter = entry.$1),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (ext.isSyncingQuotes)
                    const LinearProgressIndicator(minHeight: 2),

                  if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF131C31) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.candlestick_chart_rounded, size: 36, color: AppColors.primary),
                          SizedBox(height: 10),
                          Text('No Holdings Yet', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          SizedBox(height: 4),
                          Text(
                            'Tap "Add Stock" to record Maybank (1155.KL), Public Bank, NVDA, or any Moomoo holding.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filtered.map((h) {
                      final m = ext.computeHoldingMetrics(h);
                      final up = m.pnlLocal >= 0;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${h.name}  (${h.symbol})', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                                        Text(
                                          '${h.platform} · ${h.quantity} units @ avg ${_fmtPrice(h.avgCost, h.currency)}',
                                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(_fmtPrice(m.marketValueLocal, h.currency), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                                      if (h.currency == 'USD')
                                        Text('≈ ${_rmFmt.format(m.marketValueMyr)}', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                                    ],
                                  ),
                                ],
                              ),
                              const Divider(height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${m.hasQuote ? '7PM Close' : 'Price'}: ${_fmtPrice(m.currentPrice, h.currency)}',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    'P&L: ${up ? '+' : '−'}${_fmtPrice(m.pnlLocal.abs(), h.currency)} (${up ? '+' : ''}${m.pnlPct.toStringAsFixed(2)}%)',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: up ? AppColors.secondary : AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _openBuyMoreModal(h),
                                    icon: const Icon(Icons.add_circle_outline, size: 15),
                                    label: const Text('Buy More', style: TextStyle(fontSize: 11)),
                                  ),
                                  TextButton(
                                    onPressed: () => _openHoldingModal(existing: h),
                                    child: const Text('Edit', style: TextStyle(fontSize: 11)),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                                    onPressed: () => ext.deleteHolding(h.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
