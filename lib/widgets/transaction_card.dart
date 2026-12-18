import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';

/// Expandable card widget rendering a single [TransactionRecord] with category
/// styling, itemized receipt details, and edit/delete actions (AIO-34).
class TransactionCard extends StatefulWidget {
  final TransactionRecord transaction;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<TransactionCard> createState() => _TransactionCardState();
}

class _TransactionCardState extends State<TransactionCard> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final isIncome = transaction.isIncome;
    final matchedCategory = CategoryItem.getById(transaction.categoryId);
    final hasCategory = CategoryItem.defaultCategories
        .any((category) => category.id == transaction.categoryId);
    final categoryName = hasCategory ? matchedCategory.name : 'Uncategorized';
    final categoryIcon =
        hasCategory ? matchedCategory.icon : Icons.category_outlined;
    final title = transaction.title.trim().isEmpty
        ? categoryName
        : transaction.title.trim();
    final currency = context.watch<ProfileProvider>().currency;
    final amount = transaction.amount.abs();
    final currencyFormat = NumberFormat.currency(
      symbol: '$currency ',
      decimalDigits: 2,
    );
    final dateFormat = DateFormat('MMM d, yyyy');
    final semanticDateFormat = DateFormat('MMMM d, yyyy');
    final effectiveItems = transaction.receiptItems.isNotEmpty
        ? transaction.receiptItems
        : TransactionRecord.parseDetailsText(
            transaction.notes,
            category: categoryName,
          );
    final hasReceiptItems = effectiveItems.isNotEmpty;
    final colorScheme = Theme.of(context).colorScheme;
    final directionColor = amount == 0
        ? colorScheme.onSurfaceVariant
        : isIncome
            ? colorScheme.secondary
            : colorScheme.error;
    final amountLabel = '${isIncome ? 'Income' : 'Expense'}, $title, '
        '${amount.toStringAsFixed(2)} $currency, '
        '${semanticDateFormat.format(transaction.date)}';

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: amountLabel,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          border: Border.all(color: colorScheme.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
            onTap: hasReceiptItems
                ? () => setState(() => _isExpanded = !_isExpanded)
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        fit: FlexFit.loose,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 165),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${isIncome ? '+' : '-'}${currencyFormat.format(amount)}',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: directionColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Icon(
                        categoryIcon,
                        size: 15,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          categoryName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          dateFormat.format(transaction.date),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: directionColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isIncome ? 'INCOME' : 'EXPENSE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.35,
                            color: directionColor,
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Transaction actions',
                        icon: Icon(
                          Icons.more_vert,
                          size: 18,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints(minWidth: 32, minHeight: 32),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        onSelected: (value) {
                          if (value == 'edit') {
                            widget.onEdit();
                          } else if (value == 'delete') {
                            widget.onDelete();
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 8),
                                Text('Edit', style: TextStyle(fontSize: 13)),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: AppColors.error,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Delete',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (hasReceiptItems && _isExpanded) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Details',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    ...effectiveItems.map((item) {
                      final itemName = (item['item_name'] ?? 'Item').toString();
                      final quantity = (item['quantity'] as num?)?.toInt() ?? 1;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 1),
                        child: Text(
                          '${quantity}x $itemName',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: colorScheme.onSurfaceVariant,
                            height: 1.3,
                          ),
                        ),
                      );
                    }),
                  ],
                  if (!hasReceiptItems &&
                      transaction.notes != null &&
                      transaction.notes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      transaction.notes!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
