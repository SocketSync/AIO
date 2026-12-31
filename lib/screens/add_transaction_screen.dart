import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/finwise_extensions_models.dart';
import '../models/transaction_record.dart';
import '../providers/finwise_extensions_provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import '../utils/math_expression_parser.dart';
import '../widgets/account_selector_field.dart';
import '../widgets/responsive_page_container.dart';
import 'receipt_scanner_screen.dart';

/// Full-screen transaction entry UI for recording a new income or expense.
///
/// Captures transaction type (Expense/Income segmented toggle), RM amount,
/// description/title, category chip selection, date via `showDatePicker`, and
/// optional line-item details (plus a Smart Receipt AI scanner shortcut), then
/// submits the validated entry through [TransactionProvider.addTransaction].
class AddTransactionScreen extends StatefulWidget {
  final TransactionRecord? existingTransaction;
  final String? initialTripId;
  final String? initialAccountType;
  final String? initialAccountName;

  const AddTransactionScreen({
    super.key,
    this.existingTransaction,
    this.initialTripId,
    this.initialAccountType,
    this.initialAccountName,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  // Form controllers and transaction entry state fields
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _splitReceivedController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  String _selectedCategoryId = 'food_dining';
  String? _selectedAccountType = 'Cash';
  String? _selectedAccountName = 'Cash';
  String? _accountError;
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;

  String? _selectedTripId;
  bool _splitExpanded = false;
  String _splitMode = 'payback'; // 'payback' | 'equal'
  int _splitPeopleCount = 2;
  List<PaybackEntry> _splitEntries = [];

  @override
  void initState() {
    super.initState();
    final tx = widget.existingTransaction;
    if (tx != null) {
      _selectedType = tx.type;
      _selectedCategoryId = tx.categoryId;
      final savedName = (tx.accountName ?? '').trim();
      final savedType = (tx.accountType ?? '').trim();
      if (savedName.isNotEmpty || savedType.isNotEmpty) {
        _selectedAccountName = savedName.isNotEmpty ? savedName : 'Cash';
        _selectedAccountType = savedType.isNotEmpty ? savedType : 'Cash';
      } else {
        _selectedAccountType = 'Cash';
        _selectedAccountName = 'Cash';
      }
      _selectedDate = tx.date;
      _amountController.text = tx.amount.toStringAsFixed(2);
      _noteController.text = tx.title;
      _descriptionController.text = tx.receiptItems.isNotEmpty
          ? TransactionRecord.formatReceiptItemsToDetails(tx.receiptItems)
          : (tx.notes ?? '');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final ext = _readExt();
        if (ext == null) return;
        setState(() {
          _selectedTripId = ext.getTripIdForTx(tx.id);
          final rec = ext.getSplitRecord(tx.id);
          if (rec != null) {
            _splitMode = rec.isEqual ? 'equal' : 'payback';
            _splitPeopleCount = rec.isEqual ? rec.peopleCount : 2;
            _splitEntries = List<PaybackEntry>.from(rec.entries);
          }
        });
      });
    } else {
      if (widget.initialTripId != null && widget.initialTripId!.isNotEmpty) {
        _selectedTripId = widget.initialTripId;
      }
      final initName = (widget.initialAccountName ?? '').trim();
      final initType = (widget.initialAccountType ?? '').trim();
      if (initName.isNotEmpty) {
        _selectedAccountName = initName;
        _selectedAccountType = initType.isNotEmpty ? initType : 'Bank';
      }
    }
  }

  FinWiseExtensionsProvider? _readExt() {
    try {
      return Provider.of<FinWiseExtensionsProvider>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  FinWiseExtensionsProvider? _watchExt() {
    try {
      return Provider.of<FinWiseExtensionsProvider>(context);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _descriptionController.dispose();
    _splitReceivedController.dispose();
    super.dispose();
  }

  double _evaluatedAmount() {
    final res = MathExpressionParser.evaluate(_amountController.text);
    return res.ok ? res.value : 0.0;
  }

  void _addSplitReceivedInput() {
    final raw = _splitReceivedController.text.trim();
    if (raw.isEmpty) return;
    final parsed = MathExpressionParser.parsePaybackEntries(raw);
    if (!parsed.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(parsed.error ?? 'Invalid payback amount'), backgroundColor: AppColors.error),
      );
      return;
    }
    final now = DateTime.now();
    setState(() {
      _splitEntries = [
        ..._splitEntries,
        ...parsed.terms.map(
          (t) => PaybackEntry(
            id: 'pb_${now.microsecondsSinceEpoch}_${t.amount}',
            amount: t.amount,
            expr: t.expr,
            addedAt: now,
          ),
        ),
      ];
      _splitReceivedController.clear();
    });
  }

  void _promptNewTrip() {
    final ext = _readExt();
    if (ext == null) return;
    final nameCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Trip Group', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Trip Name',
            hintText: 'e.g. Japan27',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              final trip = ext.createTrip(name: name);
              setState(() => _selectedTripId = trip.id);
              Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  /// Validates required transaction fields (`amount > 0`, non-empty
  /// description, and selected category) and surfaces inline `Form` errors or
  /// SnackBar error messages before persisting via `TransactionProvider`.
  Future<void> _handleSave() async {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final hasAccount = (_selectedAccountType ?? '').trim().isNotEmpty &&
        (_selectedAccountName ?? '').trim().isNotEmpty;
    if (!hasAccount) {
      setState(() {
        _selectedAccountType = 'Cash';
        _selectedAccountName = 'Cash';
        _accountError = null;
      });
    }
    if (!isFormValid) return;

    final evalRes = MathExpressionParser.evaluate(_amountController.text.trim());
    final amount = evalRes.ok ? evalRes.value : 0.0;
    if (!evalRes.ok || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(evalRes.error ?? 'Please enter an amount greater than 0'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    _amountController.text = amount.toStringAsFixed(2);

    if (_selectedType == TransactionType.expense &&
        _splitReceivedController.text.trim().isNotEmpty) {
      final parsed = MathExpressionParser.parsePaybackEntries(_splitReceivedController.text.trim());
      if (parsed.ok) {
        final now = DateTime.now();
        _splitEntries = [
          ..._splitEntries,
          ...parsed.terms.map(
            (t) => PaybackEntry(
              id: 'pb_${now.microsecondsSinceEpoch}_${t.amount}',
              amount: t.amount,
              expr: t.expr,
              addedAt: now,
            ),
          ),
        ];
        _splitReceivedController.clear();
      }
    }

    if (_selectedCategoryId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a transaction category'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final provider = Provider.of<TransactionProvider>(context, listen: false);
    final rawNote = _noteController.text.trim();
    final rawDetails = _descriptionController.text.trim();
    final categoryName = CategoryItem.getById(_selectedCategoryId).name;
    final effectiveTitle = rawNote.isNotEmpty ? rawNote : categoryName;
    final parsedItems = rawDetails.isEmpty
        ? const <Map<String, dynamic>>[]
        : TransactionRecord.parseDetailsText(
            rawDetails,
            category: categoryName,
            existingItems: widget.existingTransaction?.receiptItems,
          );
    final existing = widget.existingTransaction;
    final bool success;
    if (existing != null) {
      success = await provider.updateTransaction(
        existing.copyWith(
          title: effectiveTitle,
          amount: amount,
          type: _selectedType,
          categoryId: _selectedCategoryId,
          accountType: _selectedAccountType,
          accountName: _selectedAccountName,
          date: _selectedDate,
          notes: rawDetails.isEmpty ? null : rawDetails,
          clearNotes: rawDetails.isEmpty,
          receiptItems: parsedItems,
        ),
      );
    } else {
      success = await provider.addTransaction(
        title: effectiveTitle,
        amount: amount,
        type: _selectedType,
        categoryId: _selectedCategoryId,
        accountType: _selectedAccountType,
        accountName: _selectedAccountName,
        date: _selectedDate,
        notes: rawDetails.isEmpty ? null : rawDetails,
        receiptItems: parsedItems,
      );
    }

    setState(() => _isSubmitting = false);

    if (mounted && success) {
      final ext = _readExt();
      final savedId = existing?.id ?? provider.lastCreatedTransactionId;
      if (ext != null && savedId != null && savedId.isNotEmpty) {
        if (_selectedType == TransactionType.expense &&
            _selectedTripId != null &&
            _selectedTripId!.isNotEmpty) {
          ext.linkTxToTrip(savedId, _selectedTripId);
        } else if (existing != null) {
          ext.unlinkTxFromTrip(savedId);
        }

        if (_selectedType == TransactionType.expense &&
            (_splitMode == 'equal' || _splitEntries.isNotEmpty)) {
          ext.saveSplitRecord(
            savedId,
            SplitOffsetRecord(
              mode: _splitMode,
              peopleCount: _splitPeopleCount,
              entries: _splitEntries,
              updatedAt: DateTime.now(),
            ),
          );
        } else if (existing != null) {
          ext.removeSplitRecord(savedId);
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transaction "$effectiveTitle" saved!'),
          backgroundColor: AppColors.secondary,
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _openReceiptScanner() async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => const ReceiptScannerScreen(returnExtractedToForm: true),
      ),
    );
    if (!mounted || result == null) return;

    setState(() {
      final merchant = (result['merchant'] ?? '').toString().trim();
      if (merchant.isNotEmpty) {
        _noteController.text = merchant;
      }

      final extractedAmount = (result['amount'] as num?)?.toDouble();
      if (extractedAmount != null && extractedAmount > 0) {
        _amountController.text = extractedAmount.toStringAsFixed(2);
      }

      final extractedDate = result['date'];
      if (extractedDate is DateTime) {
        _selectedDate = extractedDate;
      }

      final suggestedCategory = (result['categoryId'] ?? '').toString().trim();
      if (suggestedCategory.isNotEmpty &&
          CategoryItem.defaultCategories.any((c) => c.id == suggestedCategory)) {
        _selectedCategoryId = suggestedCategory;
      }

      final rawItems = result['items'];
      if (rawItems is List) {
        final typedItems = rawItems
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        final formatted =
            TransactionRecord.formatReceiptItemsToDetails(typedItems);
        if (formatted.isNotEmpty) {
          _descriptionController.text = formatted;
        }
      }
      // Account intentionally left untouched for manual user selection.
    });
  }

  @override
  Widget build(BuildContext context) {
    final availableCategories = CategoryItem.defaultCategories
        .where((c) => _selectedType == TransactionType.expense ? c.isExpense : !c.isExpense)
        .toList();

    // Ensure selected category is valid for chosen type
    if (!availableCategories.any((c) => c.id == _selectedCategoryId)) {
      _selectedCategoryId = availableCategories.first.id;
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Add Transaction',
          style: TextStyle(
            color: AppColors.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Smart Receipt AI Scan Banner
                InkWell(
                  onTap: _openReceiptScanner,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  child: Container(
                    padding: const EdgeInsets.all(AppTheme.cardPadding),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.document_scanner, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Smart Receipt AI',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Text('2s auto', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.secondary)),
                                ],
                              ),
                              Text(
                                'Scan Receipt with AI',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.onSurface),
                              ),
                              Text(
                                'Extract merchant, total & items',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _openReceiptScanner,
                          icon: const Icon(Icons.photo_camera, size: 14),
                          label: const Text('Scan', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.sectionSpacing),

                // 1. Expense vs Income Segmented Toggle
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedType = TransactionType.expense;
                              _selectedCategoryId = 'food_dining';
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                            decoration: BoxDecoration(
                              color: _selectedType == TransactionType.expense
                                  ? AppColors.surfaceContainerLowest
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _selectedType == TransactionType.expense
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.06),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.arrow_downward,
                                  size: 16,
                                  color: _selectedType == TransactionType.expense
                                      ? AppColors.alertCoral
                                      : AppColors.textMuted,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Expense',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedType == TransactionType.expense
                                          ? AppColors.onSurface
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedType = TransactionType.income;
                              _selectedCategoryId = 'salary';
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                            decoration: BoxDecoration(
                              color: _selectedType == TransactionType.income
                                  ? AppColors.surfaceContainerLowest
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _selectedType == TransactionType.income
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.06),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.arrow_upward,
                                  size: 16,
                                  color: _selectedType == TransactionType.income
                                      ? AppColors.secondary
                                      : AppColors.textMuted,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Income',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedType == TransactionType.income
                                          ? AppColors.onSurface
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Note Field (placed ABOVE Date so you name it before calculating)
                const Text(
                  'Note',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                    border: Border.all(color: AppColors.borderNeutral),
                  ),
                  child: TextFormField(
                    controller: _noteController,
                    autofocus: widget.existingTransaction == null,
                    style: const TextStyle(fontSize: 14, color: AppColors.onSurface),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Dinner, Sushi Mentai, AirAsia Flight',
                      prefixIcon: Icon(Icons.edit_note, color: AppColors.textMuted),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 3. Date Selection (MM/DD/YYYY)
                const Text(
                  'Date',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                      border: Border.all(color: AppColors.borderNeutral),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined, size: 20, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            DateFormat('MM/dd/yyyy').format(_selectedDate),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Amount Input Field (RM · supports calculation)
                const Row(
                  children: [
                    Text(
                      'Amount',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                    ),
                    SizedBox(width: 6),
                    Text(
                      '· supports calculation',
                      style: TextStyle(fontSize: 10, color: AppColors.outline),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                    border: Border.all(color: AppColors.borderNeutral, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'RM',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurface,
                          ),
                          decoration: const InputDecoration(
                            hintText: '0.00',
                            border: InputBorder.none,
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Enter amount';
                            final res = MathExpressionParser.evaluate(val.trim());
                            if (!res.ok || res.value <= 0) return res.error ?? 'Enter valid amount > 0';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Builder(
                  builder: (_) {
                    final raw = _amountController.text.trim();
                    if (raw.isEmpty) return const SizedBox.shrink();
                    final res = MathExpressionParser.evaluate(raw);
                    if (res.ok && res.hasOperator) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '= RM ${res.value.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary),
                            ),
                            TextButton(
                              onPressed: () => setState(() {
                                _amountController.text = res.value.toStringAsFixed(2);
                              }),
                              child: const Text('Apply', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const SizedBox(height: 20),

                // 4. Category Selector Chips
                const Text(
                  'Category',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: availableCategories.map((cat) {
                    final isSelected = cat.id == _selectedCategoryId;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategoryId = cat.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? cat.color.withValues(alpha: 0.16) : AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isSelected ? cat.color : AppColors.borderNeutral,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(cat.icon, size: 16, color: isSelected ? cat.color : AppColors.textMuted),
                            const SizedBox(width: 6),
                            Text(
                              cat.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? cat.color : AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 5. Account Selection (Cash / Malaysian Bank / TNG eWallet)
                const Text(
                  'Account',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                AccountSelectorField(
                  accountType: _selectedAccountType,
                  accountName: _selectedAccountName,
                  errorText: _accountError,
                  onSelected: (type, name) {
                    setState(() {
                      _selectedAccountType = type;
                      _selectedAccountName = name;
                      _accountError = null;
                    });
                  },
                ),
                const SizedBox(height: 20),

                // 6. Trip Group & Lightweight Split / Payback (Expense only)
                if (_selectedType == TransactionType.expense)
                  Builder(
                    builder: (_) {
                      final ext = _watchExt();
                      if (ext == null) return const SizedBox.shrink();
                      final trips = ext.trips;
                      final validTripId = trips.any((t) => t.id == _selectedTripId)
                          ? _selectedTripId
                          : null;
                      final paid = _evaluatedAmount();
                      final received = MathExpressionParser.round2(
                        _splitEntries.fold<double>(0, (s, e) => s + e.amount),
                      );
                      final net = MathExpressionParser.round2((paid - received).clamp(0, paid));
                      final each = _splitPeopleCount >= 2
                          ? MathExpressionParser.round2(paid / _splitPeopleCount)
                          : paid;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Trip Group (Optional)',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: validTripId ?? '',
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(Icons.flight_takeoff, color: AppColors.primary, size: 18),
                                    filled: true,
                                    fillColor: AppColors.surfaceContainerLowest,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                                      borderSide: const BorderSide(color: AppColors.borderNeutral),
                                    ),
                                  ),
                                  items: [
                                    const DropdownMenuItem(value: '', child: Text('None (Regular Expense)', style: TextStyle(fontSize: 13))),
                                    ...trips.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name, style: const TextStyle(fontSize: 13)))),
                                  ],
                                  onChanged: (v) => setState(() => _selectedTripId = (v == null || v.isEmpty) ? null : v),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: _promptNewTrip,
                                child: const Text('+ New'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                              border: Border.all(color: AppColors.borderNeutral),
                            ),
                            child: Column(
                              children: [
                                Material(
                                  type: MaterialType.transparency,
                                  child: ListTile(
                                    dense: true,
                                    leading: const Icon(Icons.call_split, color: AppColors.secondary, size: 20),
                                    title: const Text('Split / Payback (Optional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          received > 0
                                              ? 'Net RM ${net.toStringAsFixed(2)}'
                                              : (_splitMode == 'equal' ? '÷$_splitPeopleCount' : 'Off'),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: received > 0 ? AppColors.secondary : AppColors.textMuted,
                                          ),
                                        ),
                                        Icon(_splitExpanded ? Icons.expand_less : Icons.expand_more),
                                      ],
                                    ),
                                    onTap: () => setState(() => _splitExpanded = !_splitExpanded),
                                  ),
                                ),
                                if (_splitExpanded)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: ChoiceChip(
                                                label: const Text('Payback', style: TextStyle(fontSize: 11)),
                                                selected: _splitMode == 'payback',
                                                onSelected: (_) => setState(() => _splitMode = 'payback'),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: ChoiceChip(
                                                label: const Text('Equal Split (÷N)', style: TextStyle(fontSize: 11)),
                                                selected: _splitMode == 'equal',
                                                onSelected: (_) => setState(() => _splitMode = 'equal'),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (_splitMode == 'equal') ...[
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 6,
                                            children: [2, 3, 4, 6, 8]
                                                .map(
                                                  (n) => ChoiceChip(
                                                    label: Text('$n'),
                                                    selected: _splitPeopleCount == n,
                                                    onSelected: (_) => setState(() => _splitPeopleCount = n),
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Each: RM ${each.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                              TextButton(
                                                onPressed: paid > 0
                                                    ? () => setState(() {
                                                          _amountController.text = each.toStringAsFixed(2);
                                                          _splitMode = 'payback';
                                                          _splitEntries = [];
                                                        })
                                                    : null,
                                                child: const Text('Use my share', style: TextStyle(fontSize: 11)),
                                              ),
                                            ],
                                          ),
                                        ],
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: TextField(
                                                controller: _splitReceivedController,
                                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                decoration: const InputDecoration(
                                                  isDense: true,
                                                  labelText: 'Received back (supports calculation)',
                                                  hintText: '0.00',
                                                ),
                                                onSubmitted: (_) => _addSplitReceivedInput(),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.secondary,
                                                foregroundColor: Colors.white,
                                              ),
                                              onPressed: _addSplitReceivedInput,
                                              child: const Text('Add'),
                                            ),
                                          ],
                                        ),
                                        if (_splitEntries.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            children: _splitEntries
                                                .map(
                                                  (e) => Chip(
                                                    label: Text(
                                                      '+RM ${e.amount.toStringAsFixed(2)}${e.expr.isNotEmpty ? ' (${e.expr})' : ''}',
                                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                                                    ),
                                                    onDeleted: () => setState(() {
                                                      _splitEntries = _splitEntries.where((x) => x.id != e.id).toList();
                                                    }),
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                        ],
                                        const SizedBox(height: 8),
                                        Text(
                                          'Paid RM ${paid.toStringAsFixed(2)} − Back RM ${received.toStringAsFixed(2)} = Net RM ${net.toStringAsFixed(2)}',
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.secondary),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      );
                    },
                  ),

                // 7. Description Field (multiline textarea for details/items)
                const Text(
                  'Description',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                    border: Border.all(color: AppColors.borderNeutral),
                  ),
                  child: TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 13, color: AppColors.onSurface),
                    decoration: const InputDecoration(
                      hintText: 'Enter transaction details or receipt items...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(14),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // 7. Save Transaction Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle_outline, size: 20),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Save Transaction',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

