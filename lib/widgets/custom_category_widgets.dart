import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category_item.dart';
import '../providers/category_provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';

/// Opens a compact, Light/Dark theme-aware modal to create a custom Expense or
/// Income category with name validation, icon picker, and color swatches.
Future<CategoryItem?> showCreateCustomCategoryDialog(
  BuildContext context, {
  required bool isExpense,
}) async {
  CategoryProvider? catProvider;
  try {
    catProvider = Provider.of<CategoryProvider>(context, listen: false);
  } catch (_) {
    catProvider = null;
  }

  final nameCtrl = TextEditingController();
  String selectedIconKey = isExpense ? 'coffee' : 'savings';
  Color selectedColor = CategoryItem.customColorOptions.first;
  String? errorText;
  bool isSaving = false;

  final created = await showDialog<CategoryItem>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final semantic = dialogCtx.semanticColors;
          final isDark = Theme.of(dialogCtx).brightness == Brightness.dark;

          Future<void> handleCreate() async {
            if (isSaving) return;
            final rawName = nameCtrl.text.trim();
            final String? err;
            if (catProvider != null) {
              err = catProvider.validateCategoryName(
                rawName,
                isExpense: isExpense,
              );
            } else if (rawName.isEmpty) {
              err = 'Please enter a category name';
            } else {
              final exists = CategoryItem.forType(isExpense: isExpense).any(
                (c) => c.name.trim().toLowerCase() == rawName.toLowerCase(),
              );
              err = exists
                  ? 'A ${isExpense ? "expense" : "income"} category named "$rawName" already exists'
                  : null;
            }

            if (err != null) {
              setDialogState(() => errorText = err);
              return;
            }

            setDialogState(() {
              isSaving = true;
              errorText = null;
            });

            try {
              CategoryItem item;
              if (catProvider != null) {
                item = await catProvider.addCustomCategory(
                  name: rawName,
                  iconKey: selectedIconKey,
                  color: selectedColor,
                  isExpense: isExpense,
                );
              } else {
                final slug = rawName
                    .toLowerCase()
                    .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
                item = CategoryItem(
                  id: 'custom_${isExpense ? "exp" : "inc"}_${slug}_${DateTime.now().millisecondsSinceEpoch}',
                  name: rawName,
                  icon: CategoryItem.iconForKey(selectedIconKey),
                  color: selectedColor,
                  isExpense: isExpense,
                  isCustom: true,
                  iconKey: selectedIconKey,
                );
                CategoryItem.setCustomCategories(<CategoryItem>[
                  ...CategoryItem.customCategories,
                  item,
                ]);
              }
              if (dialogCtx.mounted) {
                Navigator.of(dialogCtx).pop(item);
              }
            } catch (e) {
              setDialogState(() {
                isSaving = false;
                errorText = e.toString().replaceFirst('Invalid argument(s): ', '');
              });
            }
          }

          return AlertDialog(
            backgroundColor: semantic.surfaceCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: semantic.borderSubtle),
            ),
            titlePadding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
            contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selectedColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    CategoryItem.iconForKey(selectedIconKey),
                    size: 18,
                    color: selectedColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isExpense ? 'New Expense Category' : 'New Income Category',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: semantic.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, size: 18, color: semantic.textSecondary),
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                ),
              ],
            ),
            content: SizedBox(
              width: 360,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Category Name',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: semantic.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      key: const Key('custom_category_name_input'),
                      controller: nameCtrl,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 28,
                      style: TextStyle(fontSize: 14, color: semantic.textPrimary),
                      onChanged: (_) {
                        if (errorText != null) {
                          setDialogState(() => errorText = null);
                        }
                      },
                      onSubmitted: (_) => handleCreate(),
                      decoration: InputDecoration(
                        hintText: isExpense
                            ? 'e.g. Coffee, Pets, Gym'
                            : 'e.g. Bonus, Dividend, Rental',
                        counterText: '',
                        errorText: errorText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Icon',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: semantic.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: CategoryItem.customIconOptions.map((opt) {
                        final isSel = opt.key == selectedIconKey;
                        return InkWell(
                          key: Key('custom_cat_icon_${opt.key}'),
                          borderRadius: BorderRadius.circular(10),
                          onTap: () =>
                              setDialogState(() => selectedIconKey = opt.key),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isSel
                                  ? selectedColor.withValues(alpha: 0.18)
                                  : semantic.surfaceElevated,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSel
                                    ? selectedColor
                                    : semantic.borderSubtle,
                                width: isSel ? 1.5 : 1,
                              ),
                            ),
                            child: Icon(
                              opt.icon,
                              size: 18,
                              color: isSel
                                  ? selectedColor
                                  : semantic.textSecondary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Color',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: semantic.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: CategoryItem.customColorOptions.map((c) {
                        final isSel = c.toARGB32() == selectedColor.toARGB32();
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedColor = c),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSel
                                    ? semantic.textPrimary
                                    : Colors.transparent,
                                width: 2.2,
                              ),
                            ),
                            child: isSel
                                ? const Icon(
                                    Icons.check,
                                    size: 15,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.of(dialogCtx).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: semantic.textSecondary,
                ),
                child: const Text('Cancel'),
              ),
              FilledButton(
                key: const Key('custom_category_create_btn'),
                onPressed: isSaving ? null : handleCreate,
                style: FilledButton.styleFrom(
                  backgroundColor:
                      isDark ? AppColors.primaryContainer : AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                ),
                child: const Text('Create'),
              ),
            ],
          );
        },
      );
    },
  );

  nameCtrl.dispose();
  return created;
}

/// Shared category chip wrap used in both Add Transaction and Edit Transaction
/// modals. Renders built-in + custom categories for the active type, allows
/// deleting custom categories with safe fallback, and appends a `+ Custom` chip.
class CategoryChipsSelector extends StatelessWidget {
  final bool isExpense;
  final String selectedCategoryId;
  final ValueChanged<String> onSelected;
  final bool compact;

  const CategoryChipsSelector({
    super.key,
    required this.isExpense,
    required this.selectedCategoryId,
    required this.onSelected,
    this.compact = false,
  });

  Future<void> _confirmDeleteCustomCategory(
    BuildContext context,
    CategoryItem cat,
    CategoryProvider? catProvider,
  ) async {
    final semantic = context.semanticColors;
    final fallbackLabel = cat.isExpense ? 'Other Expenses' : 'Other Income';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: semantic.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: semantic.borderSubtle),
        ),
        title: Text(
          'Delete "${cat.name}"?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: semantic.textPrimary,
          ),
        ),
        content: Text(
          'Any transactions currently using "${cat.name}" will safely move to $fallbackLabel.',
          style: TextStyle(fontSize: 13, color: semantic.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel', style: TextStyle(color: semantic.textSecondary)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onPrimary,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    TransactionProvider? txProvider;
    try {
      txProvider = Provider.of<TransactionProvider>(context, listen: false);
    } catch (_) {
      txProvider = null;
    }

    if (catProvider != null) {
      await catProvider.deleteCustomCategory(cat.id, txProvider: txProvider);
    } else {
      final remaining = CategoryItem.customCategories
          .where((c) => c.id != cat.id)
          .toList();
      CategoryItem.setCustomCategories(remaining);
    }

    if (selectedCategoryId == cat.id) {
      onSelected(cat.isExpense ? 'other' : 'other_income');
    }
  }

  @override
  Widget build(BuildContext context) {
    CategoryProvider? catProvider;
    try {
      catProvider = Provider.of<CategoryProvider>(context);
    } catch (_) {
      catProvider = null;
    }

    final semantic = context.semanticColors;
    final categories = catProvider?.forType(isExpense: isExpense) ??
        CategoryItem.forType(isExpense: isExpense);

    final hPad = compact ? 10.0 : 12.0;
    final vPad = compact ? 6.0 : 8.0;
    final iconSize = compact ? 14.0 : 16.0;
    final fontSize = compact ? 11.0 : 12.0;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...categories.map((cat) {
          final isSelected = cat.id == selectedCategoryId;
          return GestureDetector(
            onTap: () => onSelected(cat.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
              decoration: BoxDecoration(
                color: isSelected
                    ? cat.color.withValues(alpha: 0.18)
                    : semantic.surfaceCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isSelected ? cat.color : semantic.borderSubtle,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    cat.icon,
                    size: iconSize,
                    color: isSelected ? cat.color : semantic.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cat.name,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? cat.color : semantic.textPrimary,
                    ),
                  ),
                  if (cat.isCustom) ...[
                    const SizedBox(width: 4),
                    GestureDetector(
                      key: Key('delete_custom_cat_${cat.id}'),
                      onTap: () => _confirmDeleteCustomCategory(
                        context,
                        cat,
                        catProvider,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 2),
                        child: Icon(
                          Icons.close_rounded,
                          size: 13,
                          color: isSelected
                              ? cat.color
                              : semantic.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        // "+ Custom" chip appended at the end of both Expense and Income lists
        InkWell(
          key: Key(isExpense ? 'add_custom_expense_cat_chip' : 'add_custom_income_cat_chip'),
          borderRadius: BorderRadius.circular(24),
          onTap: () async {
            final created = await showCreateCustomCategoryDialog(
              context,
              isExpense: isExpense,
            );
            if (created != null) {
              onSelected(created.id);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
            decoration: BoxDecoration(
              color: semantic.chipBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: semantic.chipBorder,
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, size: iconSize, color: semantic.accentPrimary),
                const SizedBox(width: 4),
                Text(
                  'Custom',
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w700,
                    color: semantic.accentPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
