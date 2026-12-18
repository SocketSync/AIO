import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';
import '../utils/account_labels.dart';
import '../utils/date_time_formatter.dart';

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
  bool _isExpanded = false;

  Widget _accountPill(String label, ColorScheme colorScheme) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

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
    final note = transaction.notes ?? '';
    final hasNote = note.trim().isNotEmpty;
    final accountName = displayAccountName(transaction.accountName);
    final accountType = displayAccountType(transaction.accountType);
    final hasAccountType = accountType.isNotEmpty;
    final hasAccountName = accountName.isNotEmpty &&
        accountName.toLowerCase() != accountType.toLowerCase();
    final currency = context.watch<ProfileProvider>().currency;
    final amount = transaction.amount.abs();
    final currencyFormat = NumberFormat.currency(
      symbol: '$currency ',
      decimalDigits: 2,
    );
    final semanticDateText =
        AppDateTimeFormatter.formatLongDate(transaction.date);
    final receiptItems = transaction.receiptItems.isNotEmpty
        ? transaction.receiptItems
        : TransactionRecord.parseDetailsText(
            transaction.notes,
            category: categoryName,
          );
    final hasReceiptItems = receiptItems.isNotEmpty;
    final hasDetails = hasReceiptItems || hasNote;
    final colorScheme = Theme.of(context).colorScheme;
    final directionColor = amount == 0
        ? colorScheme.onSurfaceVariant
        : isIncome
            ? colorScheme.secondary
            : colorScheme.error;
    final amountLabel = [
      isIncome ? 'Income' : 'Expense',
      title,
      '${amount.toStringAsFixed(2)} $currency',
      semanticDateText,
      if (hasAccountName) accountName,
      if (hasAccountType) accountType,
    ].join(', ');
    void toggleDetails() => setState(() => _isExpanded = !_isExpanded);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: amountLabel,
      expanded: _isExpanded,
      hint: _isExpanded
          ? 'Collapse transaction details'
          : 'Expand transaction details',
      onTap: toggleDetails,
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
            key: const ValueKey('transaction-card-toggle'),
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
            onTap: toggleDetails,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            categoryIcon,
                            size: 15,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 150),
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
                        ],
                      ),
                      Text(
                        AppDateTimeFormatter.formatMediumDate(
                            transaction.date),
                        style: TextStyle(
                          fontSize: 11,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (hasAccountName)
                        _accountPill(accountName, colorScheme),
                      if (hasAccountType)
                        _accountPill(accountType, colorScheme),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    key: const ValueKey('transaction-card-finance'),
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Flexible(
                        fit: FlexFit.loose,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 165),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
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
                      const SizedBox(width: 8),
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
                  if (_isExpanded) ...[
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
                    if (!hasDetails)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          'No details',
                          style: TextStyle(
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                            color: colorScheme.outline,
                          ),
                        ),
                      ),
                    if (hasNote)
                      Semantics(
                        label: 'Transaction note: $note',
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: ExcludeSemantics(
                            child: Text(
                              note,
                              softWrap: true,
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ...receiptItems.map((item) {
                      final itemName = (item['item_name'] ?? 'Item').toString();
                      final quantity = (item['quantity'] as num?)?.toInt() ?? 1;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 1),
                        child: Text(
                          '${quantity}x $itemName',
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 11,
                            color: colorScheme.onSurfaceVariant,
                            height: 1.3,
                          ),
                        ),
                      );
                    }),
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
