import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/finwise_extensions_models.dart';
import '../models/transaction_record.dart';
import '../providers/finwise_extensions_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_page_container.dart';

/// Mutable item row inside the TnG-style itemized receipt Split Bill calculator.
class SplitBillItem {
  final String id;
  String name;
  int quantity;
  double price;
  final Set<String> sharedBy;

  SplitBillItem({
    required this.id,
    required this.name,
    this.quantity = 1,
    required this.price,
    Set<String>? sharedBy,
  }) : sharedBy = sharedBy ?? <String>{};

  double get lineTotal => quantity * price;
}

/// Pure calculation helper returning per-person totals including proportional
/// SST and service charge.
class SplitBillCalculator {
  static Map<String, double> computeTotals({
    required List<String> participants,
    required List<SplitBillItem> items,
    double sstPercent = 0.0,
    double serviceChargePercent = 0.0,
  }) {
    final subtotals = <String, double>{for (final p in participants) p: 0.0};
    for (final item in items) {
      final assigned = item.sharedBy.where(participants.contains).toList();
      final owners = assigned.isNotEmpty ? assigned : participants;
      if (owners.isEmpty) continue;
      final share = item.lineTotal / owners.length;
      for (final owner in owners) {
        subtotals[owner] = (subtotals[owner] ?? 0.0) + share;
      }
    }
    final multiplier = 1.0 + (sstPercent + serviceChargePercent) / 100.0;
    return subtotals.map((k, v) => MapEntry(k, double.parse((v * multiplier).toStringAsFixed(2))));
  }
}

/// TnG-style itemized receipt Split Bill screen ported from `split-bill.js`.
class SplitBillScreen extends StatefulWidget {
  final TransactionRecord? initialTransaction;

  const SplitBillScreen({super.key, this.initialTransaction});

  @override
  State<SplitBillScreen> createState() => _SplitBillScreenState();
}

class _SplitBillScreenState extends State<SplitBillScreen> {
  final List<String> _participants = ['Me', 'Friend 1', 'Friend 2'];
  final List<SplitBillItem> _items = [];
  final TextEditingController _personCtrl = TextEditingController();
  final TextEditingController _itemNameCtrl = TextEditingController();
  final TextEditingController _itemPriceCtrl = TextEditingController();
  final TextEditingController _itemQtyCtrl = TextEditingController(text: '1');

  double _sstPercent = 0.0;
  double _serviceChargePercent = 0.0;

  @override
  void initState() {
    super.initState();
    final tx = widget.initialTransaction;
    if (tx != null) {
      if (tx.receiptItems.isNotEmpty) {
        for (var i = 0; i < tx.receiptItems.length; i++) {
          final raw = tx.receiptItems[i];
          final name = (raw['item_name'] ?? raw['name'] ?? 'Item ${i + 1}').toString();
          final qty = (raw['quantity'] as num?)?.toInt() ?? 1;
          final price = (raw['price'] as num?)?.toDouble() ?? 0.0;
          _items.add(
            SplitBillItem(
              id: 'item_${DateTime.now().microsecondsSinceEpoch}_$i',
              name: name,
              quantity: qty < 1 ? 1 : qty,
              price: price > 0 ? price : (i == 0 && tx.receiptItems.length == 1 ? tx.amount : 0.0),
              sharedBy: Set<String>.from(_participants),
            ),
          );
        }
      }
      final sum = _items.fold<double>(0, (s, it) => s + it.lineTotal);
      if (_items.isEmpty || sum <= 0) {
        _items
          ..clear()
          ..add(
            SplitBillItem(
              id: 'item_tx_total',
              name: tx.title,
              quantity: 1,
              price: tx.amount,
              sharedBy: Set<String>.from(_participants),
            ),
          );
      }
    }
  }

  @override
  void dispose() {
    _personCtrl.dispose();
    _itemNameCtrl.dispose();
    _itemPriceCtrl.dispose();
    _itemQtyCtrl.dispose();
    super.dispose();
  }

  void _addParticipant() {
    final name = _personCtrl.text.trim();
    if (name.isEmpty || _participants.contains(name)) return;
    setState(() {
      _participants.add(name);
      _personCtrl.clear();
    });
  }

  void _removeParticipant(String name) {
    if (_participants.length <= 1) return;
    setState(() {
      _participants.remove(name);
      for (final item in _items) {
        item.sharedBy.remove(name);
      }
    });
  }

  void _addItem() {
    final name = _itemNameCtrl.text.trim();
    final price = double.tryParse(_itemPriceCtrl.text.trim()) ?? 0.0;
    final qty = int.tryParse(_itemQtyCtrl.text.trim()) ?? 1;
    if (name.isEmpty || price <= 0) return;
    setState(() {
      _items.add(
        SplitBillItem(
          id: 'item_${DateTime.now().microsecondsSinceEpoch}',
          name: name,
          quantity: qty < 1 ? 1 : qty,
          price: price,
          sharedBy: Set<String>.from(_participants),
        ),
      );
      _itemNameCtrl.clear();
      _itemPriceCtrl.clear();
      _itemQtyCtrl.text = '1';
    });
  }

  String _buildSummaryText(Map<String, double> totals) {
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final grand = totals.values.fold<double>(0, (s, v) => s + v);
    final buf = StringBuffer();
    buf.writeln('FinWise Split Bill Summary');
    if (widget.initialTransaction != null) {
      buf.writeln('Bill: ${widget.initialTransaction!.title}');
    }
    buf.writeln('SST: ${_sstPercent.toStringAsFixed(0)}% | Service Charge: ${_serviceChargePercent.toStringAsFixed(0)}%');
    buf.writeln('Total: ${fmt.format(grand)}');
    buf.writeln('---');
    totals.forEach((person, amount) {
      buf.writeln('$person: ${fmt.format(amount)}');
    });
    return buf.toString().trim();
  }

  Future<void> _copySummary(Map<String, double> totals) async {
    await Clipboard.setData(ClipboardData(text: _buildSummaryText(totals)));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Split summary copied to clipboard!'), backgroundColor: AppColors.secondary),
    );
  }

  void _saveAsEqualSplit() {
    final tx = widget.initialTransaction;
    if (tx == null) return;
    FinWiseExtensionsProvider? ext;
    try {
      ext = Provider.of<FinWiseExtensionsProvider>(context, listen: false);
    } catch (_) {}
    if (ext == null) return;
    ext.saveSplitRecord(
      tx.id,
      SplitOffsetRecord(
        mode: 'equal',
        peopleCount: _participants.length,
        updatedAt: DateTime.now(),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved equal split (÷${_participants.length}) on "${tx.title}"'),
        backgroundColor: AppColors.secondary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final subtotal = _items.fold<double>(0, (s, it) => s + it.lineTotal);
    final totals = SplitBillCalculator.computeTotals(
      participants: _participants,
      items: _items,
      sstPercent: _sstPercent,
      serviceChargePercent: _serviceChargePercent,
    );
    final grandTotal = totals.values.fold<double>(0, (s, v) => s + v);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Split Bill', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Copy summary',
            onPressed: _items.isEmpty ? null : () => _copySummary(totals),
            icon: const Icon(Icons.copy_all_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Participants
              const Text('Participants', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _participants.map((p) {
                  return InputChip(
                    label: Text(p),
                    onDeleted: _participants.length > 1 ? () => _removeParticipant(p) : null,
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _personCtrl,
                      onSubmitted: (_) => _addParticipant(),
                      decoration: const InputDecoration(hintText: 'Add person name', isDense: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _addParticipant,
                    icon: const Icon(Icons.person_add_alt_1, size: 17),
                    label: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tax & Service Charge
              Row(
                children: [
                  const Text('SST: ', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  for (final v in [0.0, 6.0, 8.0])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('${v.toInt()}%', style: const TextStyle(fontSize: 11.5)),
                        selected: _sstPercent == v,
                        onSelected: (_) => setState(() => _sstPercent = v),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  const SizedBox(width: 8),
                  const Text('Svc: ', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  for (final v in [0.0, 10.0])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('${v.toInt()}%', style: const TextStyle(fontSize: 11.5)),
                        selected: _serviceChargePercent == v,
                        onSelected: (_) => setState(() => _serviceChargePercent = v),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Add Receipt Item
              const Text('Items', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _itemNameCtrl,
                      decoration: const InputDecoration(hintText: 'Item name', isDense: true),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 52,
                    child: TextField(
                      controller: _itemQtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'Qty', isDense: true),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _itemPriceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onSubmitted: (_) => _addItem(),
                      decoration: const InputDecoration(hintText: 'RM', isDense: true),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(onPressed: _addItem, icon: const Icon(Icons.add)),
                ],
              ),
              const SizedBox(height: 10),
              if (_items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: Text('Add items above to split by person.', style: TextStyle(color: AppColors.textMuted))),
                )
              else
                ..._items.map((item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF131C31) : AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.quantity}x ${item.name}',
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(fmt.format(item.lineTotal), style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.close, size: 17),
                              onPressed: () => setState(() => _items.remove(item)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            ActionChip(
                              label: const Text('All', style: TextStyle(fontSize: 10.5)),
                              visualDensity: VisualDensity.compact,
                              onPressed: () => setState(() {
                                item.sharedBy
                                  ..clear()
                                  ..addAll(_participants);
                              }),
                            ),
                            ..._participants.map((p) {
                              final selected = item.sharedBy.contains(p);
                              return FilterChip(
                                label: Text(p, style: const TextStyle(fontSize: 11)),
                                selected: selected,
                                visualDensity: VisualDensity.compact,
                                onSelected: (val) => setState(() {
                                  if (val) {
                                    item.sharedBy.add(p);
                                  } else {
                                    item.sharedBy.remove(p);
                                  }
                                }),
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 12),

              // Breakdown
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Per-Person Breakdown', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        Text('Subtotal ${fmt.format(subtotal)}', style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                      ],
                    ),
                    const Divider(height: 16),
                    ...totals.entries.map((e) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(e.key, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                            Text(fmt.format(e.value), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          ],
                        ),
                      );
                    }),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Grand Total', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        Text(fmt.format(grandTotal), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: _items.isEmpty ? null : () => _copySummary(totals),
                          icon: const Icon(Icons.share_outlined, size: 17),
                          label: const Text('Copy Summary'),
                        ),
                        if (widget.initialTransaction != null)
                          OutlinedButton.icon(
                            onPressed: _saveAsEqualSplit,
                            icon: const Icon(Icons.save_outlined, size: 17),
                            label: const Text('Save Equal Split'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
