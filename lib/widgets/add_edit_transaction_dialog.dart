import 'package:flutter/material.dart';
import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../theme/app_theme.dart';
import '../utils/date_time_formatter.dart';
import 'account_selector_field.dart';

/// Modal dialog UI for creating or editing a transaction record.
///
/// Captures type toggle (Expense/Income), RM amount, category chips,
/// account selection, note/title, multiline description, and date picker
/// selection, invoking [onSave] with the validated values upon submission.
class AddEditTransactionDialog extends StatefulWidget {
  final TransactionRecord? transactionToEdit;
  final Function({
    required String title,
    required double amount,
    required TransactionType type,
    required String categoryId,
    String? accountType,
    String? accountName,
    required DateTime date,
    String? notes,
    List<Map<String, dynamic>> receiptItems,
  }) onSave;

  const AddEditTransactionDialog({
    super.key,
    this.transactionToEdit,
    required this.onSave,
  });

  @override
  State<AddEditTransactionDialog> createState() =>
      _AddEditTransactionDialogState();
}

class _AddEditTransactionDialogState extends State<AddEditTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _notesController;

  late TransactionType _selectedType;
  late String _selectedCategoryId;
  String? _selectedAccountType;
  String? _selectedAccountName;
  String? _accountError;
  late DateTime _selectedDate;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final item = widget.transactionToEdit;
    _selectedType = item?.type ?? TransactionType.expense;
    _selectedCategoryId = item?.categoryId ??
        (_selectedType == TransactionType.income ? 'salary' : 'food_dining');
    _selectedAccountType = item?.accountType;
    _selectedAccountName = item?.accountName;
    _selectedDate = item?.date ?? DateTime.now();

    _titleController = TextEditingController(text: item?.title ?? '');
    _amountController = TextEditingController(
      text: item != null ? item.amount.toStringAsFixed(2) : '',
    );
    final initialDetails = item != null && item.receiptItems.isNotEmpty
        ? TransactionRecord.formatReceiptItemsToDetails(item.receiptItems)
        : (item?.notes ?? '');
    _notesController = TextEditingController(text: initialDetails);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final minAllowed = DateTime(2020);
    final maxAllowed = DateTime.now().add(const Duration(days: 365));
    final firstDate =
        _selectedDate.isBefore(minAllowed) ? _selectedDate : minAllowed;
    final lastDate =
        _selectedDate.isAfter(maxAllowed) ? _selectedDate : maxAllowed;
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: firstDate,
      lastDate: lastDate,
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

  /// Validates form fields (`amount > 0`, non-empty note/title, and selected
  /// category) prior to invoking `widget.onSave` and closing the dialog.
  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    final isEditing = widget.transactionToEdit != null;
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final hasAccount =
        _selectedAccountType != null && _selectedAccountName != null;
    if (!isEditing && !hasAccount) {
      setState(() => _accountError = 'Please select an account');
      return;
    }
    if (isFormValid) {
      if (_selectedCategoryId.trim().isEmpty) return;
      final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
      final rawNote = _titleController.text.trim();
      final rawDetails = _notesController.text.trim();
      final categoryName = CategoryItem.getById(_selectedCategoryId).name;
      final effectiveTitle = rawNote.isNotEmpty ? rawNote : categoryName;
      final parsedItems = rawDetails.isEmpty
          ? const <Map<String, dynamic>>[]
          : TransactionRecord.parseDetailsText(
              rawDetails,
              category: categoryName,
              existingItems: widget.transactionToEdit?.receiptItems,
            );
      setState(() => _isSubmitting = true);
      try {
        final dynamic result = await Future.value(
          widget.onSave(
            title: effectiveTitle,
            amount: amount,
            type: _selectedType,
            categoryId: _selectedCategoryId,
            accountType: _selectedAccountType,
            accountName: _selectedAccountName,
            date: _selectedDate,
            notes: rawDetails.isEmpty ? null : rawDetails,
            receiptItems: parsedItems,
          ),
        );
        if (!mounted) return;
        if (result == false) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to save transaction. Please try again.'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        Navigator.of(context).pop();
      } catch (e) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Save error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.transactionToEdit != null;
    final availableCategories = CategoryItem.defaultCategories
        .where((c) => _selectedType == TransactionType.expense
            ? c.isExpense
            : !c.isExpense)
        .toList();

    // If current selected category is not in the filtered category list, select the first available
    if (!availableCategories.any((c) => c.id == _selectedCategoryId)) {
      _selectedCategoryId = availableCategories.first.id;
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Edit Transaction' : 'New Transaction',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close transaction editor',
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Type Toggle (Expense vs Income)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: _selectedType == TransactionType.expense,
                          label: 'Expense transaction type',
                          excludeSemantics: true,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedType = TransactionType.expense;
                                _selectedCategoryId = 'food_dining';
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _selectedType == TransactionType.expense
                                    ? AppColors.surfaceContainerLowest
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow:
                                    _selectedType == TransactionType.expense
                                        ? [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.05),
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
                                    color:
                                        _selectedType == TransactionType.expense
                                            ? AppColors.alertCoral
                                            : AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Expense',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedType ==
                                              TransactionType.expense
                                          ? AppColors.onSurface
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: _selectedType == TransactionType.income,
                          label: 'Income transaction type',
                          excludeSemantics: true,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedType = TransactionType.income;
                                _selectedCategoryId = 'salary';
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _selectedType == TransactionType.income
                                    ? AppColors.surfaceContainerLowest
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow:
                                    _selectedType == TransactionType.income
                                        ? [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.05),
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
                                    color:
                                        _selectedType == TransactionType.income
                                            ? AppColors.secondary
                                            : AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Income',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedType ==
                                              TransactionType.income
                                          ? AppColors.onSurface
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Date Picker Row (MM/DD/YYYY)
                const Text(
                  'Date',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                Semantics(
                  button: true,
                  label:
                      'Transaction date ${AppDateTimeFormatter.formatMediumDate(_selectedDate)}. Tap to change date',
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderNeutral),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined,
                                  size: 18, color: AppColors.textMuted),
                              const SizedBox(width: 10),
                              Text(
                                AppDateTimeFormatter.formatMediumDate(
                                    _selectedDate),
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.onSurface,
                                    fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          const Icon(Icons.edit_calendar,
                              size: 16, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Amount Input
                const Text(
                  'Amount',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderNeutral),
                  ),
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary),
                    decoration: const InputDecoration(
                      labelText: 'Amount (RM)',
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(left: 14, right: 8, top: 10),
                        child: Text(
                          'RM',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMuted),
                        ),
                      ),
                      prefixIconConstraints:
                          BoxConstraints(minWidth: 0, minHeight: 0),
                      hintText: '0.00',
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    // Inline validation: require a positive numeric amount (> 0, <= 1,000,000,000).
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter an amount';
                      }
                      final n = double.tryParse(val.trim());
                      if (n == null || n <= 0) {
                        return 'Enter a valid amount greater than 0';
                      }
                      if (n > 1000000000) {
                        return 'Amount cannot exceed RM 1,000,000,000';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Category Chips Selector
                const Text(
                  'Category',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: availableCategories.map((cat) {
                    final isSelected = cat.id == _selectedCategoryId;
                    return Semantics(
                      button: true,
                      selected: isSelected,
                      label:
                          '${cat.name} category${isSelected ? ', selected' : ''}',
                      excludeSemantics: true,
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedCategoryId = cat.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? cat.color.withValues(alpha: 0.15)
                                : AppColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? cat.color
                                  : AppColors.borderNeutral,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(cat.icon,
                                  size: 14,
                                  color: isSelected
                                      ? cat.color
                                      : AppColors.textMuted),
                              const SizedBox(width: 6),
                              Text(
                                cat.name,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? cat.color
                                      : AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Account Selection
                const Text(
                  'Account',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                AccountSelectorField(
                  accountType: _selectedAccountType,
                  accountName: _selectedAccountName,
                  errorText: _accountError,
                  borderRadius: 12,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  onSelected: (type, name) {
                    setState(() {
                      _selectedAccountType = type;
                      _selectedAccountName = name;
                      _accountError = null;
                    });
                  },
                ),
                const SizedBox(height: 14),

                // Note Input (optional)
                const Text(
                  'Note',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderNeutral),
                  ),
                  child: TextFormField(
                    controller: _titleController,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.onSurface),
                    decoration: const InputDecoration(
                      labelText: 'Note',
                      hintText: 'e.g. Aeon, Village Grocer, Starbucks',
                      prefixIcon: Icon(Icons.edit_note,
                          size: 20, color: AppColors.textMuted),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Description Field (multiline)
                const Text(
                  'Description',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderNeutral),
                  ),
                  child: TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.onSurface),
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Enter transaction details or receipt items...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                  isEditing
                                      ? Icons.check
                                      : Icons.add_circle_outline,
                                  size: 18),
                              const SizedBox(width: 8),
                              Text(
                                isEditing
                                    ? 'Update Transaction'
                                    : 'Save Transaction',
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
