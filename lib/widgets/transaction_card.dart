import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../theme/app_theme.dart';
import 'account_selector_field.dart';
import 'formatted_ai_text.dart';

/// Expandable card widget rendering a single [TransactionRecord] with category
/// styling, itemized receipt details, and edit/delete actions (AIO-34).
class TransactionCard extends StatefulWidget {
  final TransactionRecord transaction;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final double? displayAmount;
  final double? grossPaidAmount;
  final String? tripName;
  final VoidCallback? onTapTrip;
  final String? paybackBadgeText;
  final VoidCallback? onTapPayback;
  final VoidCallback? onAssignTrip;
  final VoidCallback? onSplitBill;

  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onEdit,
    required this.onDelete,
    this.displayAmount,
    this.grossPaidAmount,
    this.tripName,
    this.onTapTrip,
    this.paybackBadgeText,
    this.onTapPayback,
    this.onAssignTrip,
    this.onSplitBill,
  });

  @override
  State<TransactionCard> createState() => _TransactionCardState();
}

class _TransactionCardState extends State<TransactionCard> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final category = CategoryItem.getById(transaction.categoryId);
    final isIncome = transaction.isIncome;
    final semantic = context.semanticColors;
    final currencyFormat = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final dateFormat = DateFormat('MMM d, yyyy');
    final cleanNotes = TextSanitizer.clean(
      TransactionRecord.stripAccountTag(transaction.notes),
    );
    final rawEffectiveItems = transaction.receiptItems.isNotEmpty
        ? transaction.receiptItems
        : TransactionRecord.parseDetailsText(cleanNotes, category: category.name);
    final effectiveItems = rawEffectiveItems
        .map((item) {
          final cleanedName = TextSanitizer.toPlainText(
            TransactionRecord.stripAccountTag(
              (item['item_name'] ?? item['name'] ?? '').toString(),
            ),
          );
          if (cleanedName.isEmpty) return null;
          return <String, dynamic>{...item, 'item_name': cleanedName};
        })
        .whereType<Map<String, dynamic>>()
        .toList();
    final hasReceiptItems = effectiveItems.isNotEmpty;
    final strippedTitle = TextSanitizer.toPlainText(
      TransactionRecord.stripAccountTag(transaction.title),
    );
    final displayTitle = strippedTitle.isNotEmpty ? strippedTitle : 'Transaction';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: semantic.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: semantic.borderSubtle),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        onTap: hasReceiptItems
            ? () => setState(() => _isExpanded = !_isExpanded)
            : null,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.cardPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  category.icon,
                  color: category.color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),

              // Description, Minimalist Details & Date/Category
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: semantic.textPrimary,
                              fontFamilyFallback: TextSanitizer.multilingualFontFallback,
                            ),
                          ),
                        ),
                        if (hasReceiptItems) ...[
                          const SizedBox(width: 6),
                          const Text(
                            '🧾',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                    if (hasReceiptItems && _isExpanded) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Details:',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: semantic.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      ...effectiveItems.map((item) {
                        final itemName = TextSanitizer.toPlainText((item['item_name'] ?? 'Item').toString());
                        final qty = (item['quantity'] as num?)?.toInt() ?? 1;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 1),
                          child: Text(
                            '${qty}x ${itemName.isEmpty ? "Item" : itemName}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: semantic.textSecondary,
                              height: 1.3,
                              fontFamilyFallback: TextSanitizer.multilingualFontFallback,
                            ),
                          ),
                        );
                      }),
                    ],
                    const SizedBox(height: 4),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        Text(
                          category.name,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: semantic.textSecondary,
                          ),
                        ),
                        Text('•', style: TextStyle(fontSize: 11, color: semantic.textSecondary)),
                        Text(
                          dateFormat.format(transaction.date),
                          style: TextStyle(
                            fontSize: 11,
                            color: semantic.textSecondary,
                          ),
                        ),
                        if (transaction.accountName != null &&
                            transaction.accountName!.trim().isNotEmpty) ...[
                          Text('•', style: TextStyle(fontSize: 11, color: semantic.textSecondary)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: semantic.chipBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: semantic.chipBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (malaysianBankLogos.containsKey(transaction.accountName!.trim())) ...[
                                  buildBankLogoBadge(
                                    transaction.accountName!.trim(),
                                    width: 16,
                                    height: 14,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Text(
                                  transaction.accountName!,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: semantic.chipText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (!isIncome &&
                        ((widget.tripName != null && widget.tripName!.isNotEmpty) ||
                            (widget.paybackBadgeText != null && widget.paybackBadgeText!.isNotEmpty) ||
                            widget.onAssignTrip != null)) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (widget.tripName != null && widget.tripName!.isNotEmpty)
                            InkWell(
                              onTap: widget.onTapTrip,
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: semantic.chipBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: semantic.chipBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.flight_takeoff, size: 11, color: semantic.chipText),
                                    const SizedBox(width: 3),
                                    Text(
                                      widget.tripName!,
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: semantic.chipText),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else if (widget.onAssignTrip != null)
                            InkWell(
                              onTap: widget.onAssignTrip,
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: semantic.chipBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: semantic.chipBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.flight_takeoff, size: 11, color: semantic.chipText),
                                    const SizedBox(width: 3),
                                    Text(
                                      'Trip',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: semantic.chipText),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (widget.paybackBadgeText != null && widget.paybackBadgeText!.isNotEmpty)
                            InkWell(
                              onTap: widget.onTapPayback,
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: semantic.badgeIncomeBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: semantic.textIncome.withValues(alpha: 0.35)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.payments_outlined, size: 11, color: semantic.textIncome),
                                    const SizedBox(width: 3),
                                    Text(
                                      widget.paybackBadgeText!,
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: semantic.textIncome),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (!hasReceiptItems && cleanNotes.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        cleanNotes,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontStyle: FontStyle.italic,
                          color: semantic.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Amount
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${isIncome ? '+' : '-'}${currencyFormat.format(widget.displayAmount ?? transaction.amount)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isIncome ? semantic.textIncome : semantic.textExpense,
                        ),
                      ),
                    ),
                  ),
                  if (!isIncome && widget.grossPaidAmount != null) ...[
                    Text(
                      'Paid ${currencyFormat.format(widget.grossPaidAmount!)}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: semantic.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isIncome
                          ? semantic.badgeIncomeBg
                          : semantic.badgeExpenseBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isIncome ? 'INCOME' : 'EXPENSE',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: isIncome ? semantic.textIncome : semantic.textExpense,
                      ),
                    ),
                  ),
                ],
              ),

              // Context Menu (Edit & Delete)
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, size: 20, color: semantic.textSecondary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                onSelected: (val) {
                  if (val == 'split') {
                    widget.onSplitBill?.call();
                  } else if (val == 'edit') {
                    widget.onEdit();
                  } else if (val == 'delete') {
                    widget.onDelete();
                  }
                },
                itemBuilder: (context) => [
                  if (widget.onSplitBill != null && !isIncome)
                    const PopupMenuItem(
                      value: 'split',
                      child: Row(
                        children: [
                          Icon(Icons.call_split_rounded, size: 18, color: AppColors.secondary),
                          SizedBox(width: 8),
                          Text('Split Bill', style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text('Edit', style: TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(fontSize: 13, color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
