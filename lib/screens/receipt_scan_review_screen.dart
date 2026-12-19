import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_page_container.dart';

/// Structured payload passed to and returned from [ReceiptScanReviewScreen] (AIO-165).
class ReceiptScanReviewData {
  final String merchant;
  final double amount;
  final DateTime date;
  final String categoryId;
  final List<Map<String, dynamic>> items;
  final String? notes;
  final String? engineLabel;
  final String? scanDuration;

  const ReceiptScanReviewData({
    required this.merchant,
    required this.amount,
    required this.date,
    required this.categoryId,
    this.items = const [],
    this.notes,
    this.engineLabel,
    this.scanDuration,
  });

  double get itemsSubtotal => items.fold(0.0, (sum, item) {
        final price = (item['price'] as num?)?.toDouble() ?? 0.0;
        final qty = (item['quantity'] as num?)?.toInt() ?? 1;
        return sum + (price * (qty < 1 ? 1 : qty));
      });
}

/// Reusable review-and-edit receipt content used both inside
/// [ReceiptScanReviewScreen] and the inline preview state of
/// [ReceiptScannerScreen] (AIO-165).
class ReceiptScanReviewContent extends StatelessWidget {
  final TextEditingController merchantController;
  final TextEditingController amountController;
  final TextEditingController? notesController;
  final DateTime selectedDate;
  final String selectedCategoryId;
  final List<Map<String, dynamic>> extractedItems;
  final bool isConfirming;
  final String? engineLabel;
  final VoidCallback onPickDate;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onAddItem;
  final ValueChanged<int>? onEditItem;
  final ValueChanged<int> onRemoveItem;
  final VoidCallback onConfirm;
  final VoidCallback onRetake;
  final List<Widget> extraHeaderWidgets;
  final List<Widget> extraValidationWidgets;

  const ReceiptScanReviewContent({
    super.key,
    required this.merchantController,
    required this.amountController,
    this.notesController,
    required this.selectedDate,
    required this.selectedCategoryId,
    required this.extractedItems,
    required this.isConfirming,
    this.engineLabel,
    required this.onPickDate,
    required this.onCategoryChanged,
    required this.onAddItem,
    this.onEditItem,
    required this.onRemoveItem,
    required this.onConfirm,
    required this.onRetake,
    this.extraHeaderWidgets = const [],
    this.extraValidationWidgets = const [],
  });

  double get _itemsSubtotal => extractedItems.fold(0.0, (sum, item) {
        final price = (item['price'] as num?)?.toDouble() ?? 0.0;
        final qty = (item['quantity'] as num?)?.toInt() ?? 1;
        return sum + (price * (qty < 1 ? 1 : qty));
      });

  TransactionProvider? _maybeWatchTxProvider(BuildContext context) {
    try {
      return Provider.of<TransactionProvider>(context);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenseCategories =
        CategoryItem.defaultCategories.where((c) => c.isExpense).toList();
    final effectiveCategoryId =
        expenseCategories.any((c) => c.id == selectedCategoryId)
            ? selectedCategoryId
            : expenseCategories.first.id;
    final txProv = _maybeWatchTxProvider(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...extraHeaderWidgets,
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderNeutral),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Review & Edit Extracted Details',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.growthMintSubtle,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      engineLabel ?? 'Parsed',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('review_merchant_field'),
                controller: merchantController,
                decoration: const InputDecoration(
                  labelText: 'Merchant / Description',
                  prefixIcon: Icon(Icons.storefront, size: 18),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('review_amount_field'),
                      controller: amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Total Amount (RM)',
                        prefixText: 'RM ',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      button: true,
                      label:
                          'Transaction date ${DateFormat('yyyy-MM-dd').format(selectedDate)}. Tap to change date',
                      child: InkWell(
                        onTap: onPickDate,
                        borderRadius: BorderRadius.circular(8),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date',
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                              DateFormat('yyyy-MM-dd').format(selectedDate)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: effectiveCategoryId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: expenseCategories
                    .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name, overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) onCategoryChanged(val);
                },
              ),
              if (notesController != null) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              ...extraValidationWidgets,
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Extracted Line Items (${extractedItems.length})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onAddItem,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Item'),
                  ),
                ],
              ),
              if (extractedItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No line items extracted. Tap "Add Item" if you want itemized tracking.',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                )
              else ...[
                ...List.generate(extractedItems.length, (idx) {
                  final item = extractedItems[idx];
                  final name = (item['item_name'] ?? 'Item').toString();
                  final qty = (item['quantity'] as num?)?.toInt() ?? 1;
                  final price = (item['price'] as num?)?.toDouble() ?? 0.0;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${qty}x $name',
                        style: const TextStyle(fontSize: 13)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'RM ${price.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        if (onEditItem != null)
                          IconButton(
                            tooltip: 'Edit item',
                            icon: const Icon(Icons.edit_outlined,
                                size: 16, color: AppColors.primary),
                            onPressed: () => onEditItem!(idx),
                          ),
                        IconButton(
                          tooltip: 'Remove item',
                          icon: const Icon(Icons.close,
                              size: 16, color: AppColors.alertCoral),
                          onPressed: () => onRemoveItem(idx),
                        ),
                      ],
                    ),
                  );
                }),
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Items Subtotal',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Text(
                        'RM ${_itemsSubtotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (txProv != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.alertCoralSubtle,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.auto_awesome,
                          size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          txProv.aiPurchaseInsight,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.onSurface,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: isConfirming ? null : onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: isConfirming
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Confirm & Log Expense',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: TextButton.icon(
            onPressed: onRetake,
            icon:
                const Icon(Icons.refresh, size: 16, color: AppColors.textMuted),
            label: const Text(
              'Retake / Scan Another Receipt',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}

/// Dedicated Receipt Scan Review Screen for inspecting, editing, and confirming
/// extracted receipt metadata and line items (AIO-165).
class ReceiptScanReviewScreen extends StatefulWidget {
  final ReceiptScanReviewData initialData;
  final Future<bool> Function(ReceiptScanReviewData confirmed)? onConfirm;

  const ReceiptScanReviewScreen({
    super.key,
    required this.initialData,
    this.onConfirm,
  });

  @override
  State<ReceiptScanReviewScreen> createState() =>
      _ReceiptScanReviewScreenState();
}

class _ReceiptScanReviewScreenState extends State<ReceiptScanReviewScreen> {
  late final TextEditingController _merchantController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late DateTime _selectedDate;
  late String _selectedCategoryId;
  late List<Map<String, dynamic>> _items;
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _merchantController =
        TextEditingController(text: widget.initialData.merchant);
    _amountController = TextEditingController(
      text: widget.initialData.amount.toStringAsFixed(2),
    );
    _notesController =
        TextEditingController(text: widget.initialData.notes ?? '');
    _selectedDate = widget.initialData.date;
    _selectedCategoryId = widget.initialData.categoryId;
    _items = widget.initialData.items
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _openItemDialog({int? editIndex}) async {
    final existing = editIndex != null ? _items[editIndex] : null;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ReceiptLineItemDialog(
        categoryName: CategoryItem.getById(_selectedCategoryId).name,
        existingItem: existing,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (editIndex != null) {
        final copy = List<Map<String, dynamic>>.from(_items);
        copy[editIndex] = result;
        _items = copy;
      } else {
        _items = [..._items, result];
      }
    });
  }

  Future<void> _handleConfirm() async {
    final merchant = _merchantController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (merchant.isEmpty || amount <= 0 || amount > 1000000000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Please provide a valid merchant name and positive amount.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final confirmed = ReceiptScanReviewData(
      merchant: merchant,
      amount: amount,
      date: _selectedDate,
      categoryId: _selectedCategoryId,
      items: List<Map<String, dynamic>>.from(_items),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      engineLabel: widget.initialData.engineLabel,
      scanDuration: widget.initialData.scanDuration,
    );

    if (widget.onConfirm != null) {
      setState(() => _isConfirming = true);
      final ok = await widget.onConfirm!(confirmed);
      if (!mounted) return;
      setState(() => _isConfirming = false);
      if (ok) {
        Navigator.of(context).pop(confirmed);
      }
      return;
    }

    TransactionProvider? txProv;
    try {
      txProv = Provider.of<TransactionProvider>(context, listen: false);
    } on ProviderNotFoundException {
      txProv = null;
    }

    if (txProv == null) {
      Navigator.of(context).pop(confirmed);
      return;
    }

    setState(() => _isConfirming = true);
    final success = await txProv.addTransaction(
      title: confirmed.merchant,
      amount: confirmed.amount,
      type: TransactionType.expense,
      categoryId: confirmed.categoryId,
      date: confirmed.date,
      notes: confirmed.notes ??
          (confirmed.items.isNotEmpty
              ? TransactionRecord.formatReceiptItemsToDetails(confirmed.items)
              : 'AI Receipt Scanner Extraction'),
      receiptItems: confirmed.items,
    );
    if (!mounted) return;
    setState(() => _isConfirming = false);
    if (success) {
      Navigator.of(context).pop(confirmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'Receipt Review',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          maxWidth: 520,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.16)),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.receipt_long,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _merchantController.text.trim().isEmpty
                                ? 'Extracted Receipt'
                                : _merchantController.text.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            '${_items.length} item${_items.length == 1 ? '' : 's'} • Check totals before saving',
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ReceiptScanReviewContent(
                merchantController: _merchantController,
                amountController: _amountController,
                notesController: _notesController,
                selectedDate: _selectedDate,
                selectedCategoryId: _selectedCategoryId,
                extractedItems: _items,
                isConfirming: _isConfirming,
                engineLabel: widget.initialData.engineLabel,
                onPickDate: _pickDate,
                onCategoryChanged: (val) =>
                    setState(() => _selectedCategoryId = val),
                onAddItem: () => _openItemDialog(),
                onEditItem: (idx) => _openItemDialog(editIndex: idx),
                onRemoveItem: (idx) {
                  setState(() {
                    _items = List<Map<String, dynamic>>.from(_items)
                      ..removeAt(idx);
                  });
                },
                onConfirm: _handleConfirm,
                onRetake: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog for adding or editing a single receipt line item (AIO-165).
class ReceiptLineItemDialog extends StatefulWidget {
  final String categoryName;
  final Map<String, dynamic>? existingItem;

  const ReceiptLineItemDialog({
    super.key,
    required this.categoryName,
    this.existingItem,
  });

  @override
  State<ReceiptLineItemDialog> createState() => _ReceiptLineItemDialogState();
}

class _ReceiptLineItemDialogState extends State<ReceiptLineItemDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    final ex = widget.existingItem;
    _nameCtrl = TextEditingController(
      text: (ex?['item_name'] ?? '').toString(),
    );
    _qtyCtrl = TextEditingController(
      text: ((ex?['quantity'] as num?)?.toInt() ?? 1).toString(),
    );
    _priceCtrl = TextEditingController(
      text: ((ex?['price'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingItem != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Receipt Line Item' : 'Add Receipt Line Item'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('line_item_name_field'),
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Item Name'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('line_item_qty_field'),
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Qty'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const Key('line_item_price_field'),
                  controller: _priceCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Price (RM)'),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('line_item_save_btn'),
          onPressed: () {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) return;
            final qty =
                (int.tryParse(_qtyCtrl.text.trim()) ?? 1).clamp(1, 999);
            final price = (double.tryParse(_priceCtrl.text.trim()) ?? 0.0)
                .clamp(0.0, 1000000.0);
            Navigator.pop(context, {
              'item_name': name,
              'quantity': qty,
              'price': price,
              'category':
                  (widget.existingItem?['category'] ?? widget.categoryName)
                      .toString(),
            });
          },
          child: Text(isEdit ? 'Save Item' : 'Add Item'),
        ),
      ],
    );
  }
}
