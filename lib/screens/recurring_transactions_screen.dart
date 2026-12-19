import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/recurring_transaction.dart';
import '../models/transaction_record.dart';
import '../providers/recurring_transaction_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_page_container.dart';

/// Recurring Transactions Management UI (AIO-164).
class RecurringTransactionsScreen extends StatefulWidget {
  const RecurringTransactionsScreen({super.key});

  @override
  State<RecurringTransactionsScreen> createState() =>
      _RecurringTransactionsScreenState();
}

class _RecurringTransactionsScreenState
    extends State<RecurringTransactionsScreen> {
  String? _loadedForUser;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    String? userId;
    try {
      userId = context.read<AuthService>().currentUser?.id;
    } on ProviderNotFoundException {
      userId = null;
    }
    final target = userId ?? 'guest_user';
    if (_loadedForUser == target) return;
    _loadedForUser = target;
    final provider = context.read<RecurringTransactionProvider>();
    if (provider.currentUserId != target) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) provider.loadForUser(target);
      });
    }
  }

  TransactionProvider? _maybeReadTxProvider() {
    try {
      return context.read<TransactionProvider>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _openEditor(
    RecurringTransactionProvider provider, {
    RecurringTransaction? existing,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _RecurringRuleDialog(
        provider: provider,
        existing: existing,
      ),
    );
  }

  Future<void> _logNow(
    RecurringTransactionProvider provider,
    RecurringTransaction rule,
  ) async {
    final txProvider = _maybeReadTxProvider();
    final messenger = ScaffoldMessenger.of(context);
    if (txProvider != null) {
      await txProvider.addTransaction(
        title: rule.title,
        amount: rule.amount,
        type: rule.type,
        categoryId: rule.categoryId,
        date: DateTime.now(),
        notes: rule.notes ?? 'Recurring (${rule.frequency.label})',
      );
    }
    await provider.markLogged(rule.id);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text('Logged "${rule.title}" (RM ${rule.amount.toStringAsFixed(2)})'),
        backgroundColor: AppColors.secondary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmtMoney = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final fmtDate = DateFormat('d MMM yyyy');

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'Recurring Transactions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      floatingActionButton: Consumer<RecurringTransactionProvider>(
        builder: (context, provider, _) => FloatingActionButton.extended(
          key: const Key('add_recurring_fab'),
          onPressed: () => _openEditor(provider),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.repeat),
          label: const Text('Add Schedule'),
        ),
      ),
      body: SafeArea(
        child: Consumer<RecurringTransactionProvider>(
          builder: (context, provider, _) {
            final rules = provider.rules;
            return ResponsivePageContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppTheme.cardPadding),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryContainer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius:
                          BorderRadius.circular(AppTheme.cardBorderRadius),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'EST. MONTHLY RECURRING',
                                style: TextStyle(
                                  fontSize: 10,
                                  letterSpacing: 1.0,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryFixedDim,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                fmtMoney.format(provider.monthlyRecurringEstimate),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${provider.activeRules.length} Active',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (provider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (rules.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: AppTheme.cardDecoration(),
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_repeat_rounded,
                            size: 46,
                            color: AppColors.primary.withValues(alpha: 0.35),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'No recurring schedules yet',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Automate rent, salary, utilities, or subscriptions so you never miss a due date.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...rules.map((rule) {
                      final cat = CategoryItem.getById(rule.categoryId);
                      final isIncome = rule.type == TransactionType.income;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: AppTheme.cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      cat.color.withValues(alpha: 0.14),
                                  child: Icon(cat.icon,
                                      color: cat.color, size: 20),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        rule.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${rule.frequency.label} • Next: ${fmtDate.format(rule.nextDueDate)}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${isIncome ? '+' : '-'}${fmtMoney.format(rule.amount)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isIncome
                                        ? AppColors.secondary
                                        : AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Switch(
                                  value: rule.isActive,
                                  onChanged: (val) =>
                                      provider.toggleActive(rule.id, val),
                                ),
                                Text(
                                  rule.isActive ? 'Active' : 'Paused',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const Spacer(),
                                TextButton.icon(
                                  onPressed: rule.isActive
                                      ? () => _logNow(provider, rule)
                                      : null,
                                  icon: const Icon(Icons.playlist_add_check,
                                      size: 16),
                                  label: const Text('Log Now',
                                      style: TextStyle(fontSize: 12)),
                                ),
                                IconButton(
                                  tooltip: 'Edit schedule',
                                  icon: const Icon(Icons.edit_outlined,
                                      size: 18, color: AppColors.primary),
                                  onPressed: () =>
                                      _openEditor(provider, existing: rule),
                                ),
                                IconButton(
                                  tooltip: 'Delete schedule',
                                  icon: const Icon(Icons.delete_outline,
                                      size: 18, color: AppColors.error),
                                  onPressed: () => provider.deleteRule(rule.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 76),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RecurringRuleDialog extends StatefulWidget {
  final RecurringTransactionProvider provider;
  final RecurringTransaction? existing;

  const _RecurringRuleDialog({
    required this.provider,
    this.existing,
  });

  @override
  State<_RecurringRuleDialog> createState() => _RecurringRuleDialogState();
}

class _RecurringRuleDialogState extends State<_RecurringRuleDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late TransactionType _type;
  late String _categoryId;
  late RecurrenceFrequency _frequency;
  late DateTime _startDate;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _titleController = TextEditingController(text: ex?.title ?? '');
    _amountController = TextEditingController(
      text: ex != null ? ex.amount.toStringAsFixed(2) : '',
    );
    _notesController = TextEditingController(text: ex?.notes ?? '');
    _type = ex?.type ?? TransactionType.expense;
    _categoryId = ex?.categoryId ??
        (_type == TransactionType.income ? 'salary' : 'bills_utilities');
    _frequency = ex?.frequency ?? RecurrenceFrequency.monthly;
    _startDate = ex?.startDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isExpense = _type == TransactionType.expense;
    final categories = CategoryItem.defaultCategories
        .where((c) => c.isExpense == isExpense)
        .toList();
    if (!categories.any((c) => c.id == _categoryId)) {
      _categoryId = categories.first.id;
    }

    return AlertDialog(
      title: Text(widget.existing == null
          ? 'New Recurring Schedule'
          : 'Edit Recurring Schedule'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                    value: TransactionType.expense, label: Text('Expense')),
                ButtonSegment(
                    value: TransactionType.income, label: Text('Income')),
              ],
              selected: {_type},
              onSelectionChanged: (vals) {
                setState(() {
                  _type = vals.first;
                  _categoryId = _type == TransactionType.income
                      ? 'salary'
                      : 'bills_utilities';
                });
              },
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('recurring_title_field'),
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Monthly Rent, Unifi WiFi',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('recurring_amount_field'),
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount (RM)',
                prefixText: 'RM ',
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Category'),
              items: categories
                  .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _categoryId = val);
              },
            ),
            const SizedBox(height: 12),
            const Text(
              'Frequency',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: RecurrenceFrequency.values.map((freq) {
                return ChoiceChip(
                  label: Text(freq.label),
                  selected: _frequency == freq,
                  onSelected: (_) => setState(() => _frequency = freq),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _startDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (picked != null && mounted) {
                  setState(() => _startDate = picked);
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Start Date'),
                child: Text(DateFormat('yyyy-MM-dd').format(_startDate)),
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: const TextStyle(fontSize: 12, color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save_recurring_btn'),
          onPressed: () async {
            final navigator = Navigator.of(context);
            final amount =
                double.tryParse(_amountController.text.trim()) ?? 0.0;
            final existing = widget.existing;
            final err = existing == null
                ? await widget.provider.addRule(
                    title: _titleController.text,
                    amount: amount,
                    type: _type,
                    categoryId: _categoryId,
                    frequency: _frequency,
                    startDate: _startDate,
                    notes: _notesController.text.trim().isEmpty
                        ? null
                        : _notesController.text.trim(),
                  )
                : await widget.provider.updateRule(
                    existing.copyWith(
                      title: _titleController.text.trim(),
                      amount: amount,
                      type: _type,
                      categoryId: _categoryId,
                      frequency: _frequency,
                      startDate: _startDate,
                      notes: _notesController.text.trim(),
                    ),
                  );
            if (!mounted) return;
            if (err != null) {
              setState(() => _errorText = err);
              return;
            }
            navigator.pop();
          },
          child: Text(widget.existing == null ? 'Save Schedule' : 'Update'),
        ),
      ],
    );
  }
}
