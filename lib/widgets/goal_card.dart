// ============================================================
// FinWise: GoalCard Widget
// Modular, stateless card for a single SavingsGoal.
// Handles: In Progress, Completed (green), Overdue (red),
//          Zero Progress (0 %), Overfunded (saved > target),
//          dark mode parity, pacing hint, and inline deposit CTA (AIO-181).
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/savings_goal.dart';
import '../theme/app_theme.dart';
import '../utils/date_time_formatter.dart';

class GoalCard extends StatelessWidget {
  final SavingsGoal goal;
  final VoidCallback? onDeposit;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const GoalCard({
    super.key,
    required this.goal,
    this.onDeposit,
    this.onEdit,
    this.onDelete,
  });

  // ---- Color & Label helpers -----------------------------------------------

  Color _accentColor(bool isDark) {
    switch (goal.status) {
      case GoalStatus.completed:
        return isDark ? AppColors.secondaryFixed : AppColors.secondary;
      case GoalStatus.overdue:
        return AppColors.alertCoral;
      case GoalStatus.inProgress:
        return isDark ? AppColors.primaryFixedDim : AppColors.primary;
    }
  }

  Color _borderColor(bool isDark) {
    switch (goal.status) {
      case GoalStatus.completed:
        return _accentColor(isDark).withValues(alpha: 0.45);
      case GoalStatus.overdue:
        return AppColors.alertCoral.withValues(alpha: 0.55);
      case GoalStatus.inProgress:
        return isDark ? Colors.white12 : AppColors.borderNeutral;
    }
  }

  Color _bgColor(bool isDark) {
    switch (goal.status) {
      case GoalStatus.completed:
        return isDark
            ? AppColors.secondary.withValues(alpha: 0.14)
            : AppColors.growthMintSubtle;
      case GoalStatus.overdue:
        return isDark
            ? AppColors.alertCoral.withValues(alpha: 0.14)
            : AppColors.alertCoralSubtle;
      case GoalStatus.inProgress:
        return isDark
            ? const Color(0xFF1E293B)
            : AppColors.surfaceContainerLowest;
    }
  }

  int _daysUntilTarget() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(
      goal.targetDate.year,
      goal.targetDate.month,
      goal.targetDate.day,
    );
    return target.difference(today).inDays;
  }

  String _daysRemainingLabel(int daysLeft) {
    if (daysLeft == 0) return 'Due today';
    if (daysLeft == 1) return '1 day left';
    return '$daysLeft days left';
  }

  Widget _buildStatusBadge(bool isDark) {
    final accent = _accentColor(isDark);
    switch (goal.status) {
      case GoalStatus.completed:
        return _Badge(
          label: '✓ Completed',
          textColor: accent,
          bgColor: accent.withValues(alpha: isDark ? 0.2 : 0.14),
        );
      case GoalStatus.overdue:
        final d = goal.daysOverdue;
        return _Badge(
          label: d > 0
              ? '⚠ Overdue by $d ${d == 1 ? 'day' : 'days'}'
              : '⚠ Overdue',
          textColor: AppColors.alertCoral,
          bgColor: AppColors.alertCoral.withValues(alpha: isDark ? 0.2 : 0.12),
        );
      case GoalStatus.inProgress:
        return _Badge(
          label: '${goal.completionPercentage.toStringAsFixed(0)}%',
          textColor: accent,
          bgColor: accent.withValues(alpha: isDark ? 0.18 : 0.08),
        );
    }
  }

  // ---- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : AppColors.onSurface;
    final secondaryText = isDark ? Colors.white70 : AppColors.onSurfaceVariant;
    final mutedText = isDark ? Colors.white60 : AppColors.textMuted;
    final accent = _accentColor(isDark);

    final currencyFmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);

    final isOverfunded = goal.currentSavedAmount > goal.targetAmount;
    final daysLeft = _daysUntilTarget();
    final dailyPace = (!goal.isCompleted &&
            !goal.isOverdue &&
            goal.remainingAmount > 0 &&
            daysLeft >= 1)
        ? goal.remainingAmount / daysLeft
        : null;

    return Semantics(
      label:
          'Savings goal ${goal.goalName}, ${goal.completionPercentage.toStringAsFixed(0)} percent funded, saved ${currencyFmt.format(goal.currentSavedAmount)} of ${currencyFmt.format(goal.targetAmount)}',
      child: Container(
        decoration: BoxDecoration(
          color: _bgColor(isDark),
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          border: Border.all(color: _borderColor(isDark), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---- Row 1: Icon + Name + Status badge + Menu ------------------
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      goal.isCompleted
                          ? Icons.emoji_events_rounded
                          : goal.isOverdue
                              ? Icons.warning_rounded
                              : Icons.savings_rounded,
                      color: accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.goalName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Target: ${AppDateTimeFormatter.formatMediumDate(goal.targetDate)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: goal.isOverdue
                                    ? AppColors.alertCoral
                                    : mutedText,
                                fontWeight: goal.isOverdue
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            if (!goal.isCompleted && !goal.isOverdue)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _daysRemainingLabel(daysLeft),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  _buildStatusBadge(isDark),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, size: 20, color: mutedText),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 32, minHeight: 32),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    onSelected: (val) {
                      if (val == 'deposit') onDeposit?.call();
                      if (val == 'edit') onEdit?.call();
                      if (val == 'delete') onDelete?.call();
                    },
                    itemBuilder: (_) => [
                      if (!goal.isCompleted)
                        const PopupMenuItem(
                          value: 'deposit',
                          child: Row(
                            children: [
                              Icon(Icons.add_circle_outline,
                                  size: 18, color: AppColors.secondary),
                              SizedBox(width: 8),
                              Text('Add Deposit',
                                  style: TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined,
                                size: 18, color: AppColors.primary),
                            SizedBox(width: 8),
                            Text('Edit', style: TextStyle(fontSize: 13)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline,
                                size: 18, color: AppColors.alertCoral),
                            SizedBox(width: 8),
                            Text('Delete',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.alertCoral)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // ---- Animated Progress Bar -------------------------------------
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0.0,
                  end: goal.progressFraction.clamp(0.0, 1.0),
                ),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                builder: (context, animatedValue, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: animatedValue,
                    minHeight: 8,
                    backgroundColor: accent.withValues(alpha: 0.14),
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ---- Row 2: Amounts ---------------------------------------------
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SAVED',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 9,
                              letterSpacing: 0.6,
                              color: mutedText,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            currencyFmt.format(goal.currentSavedAmount),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'TARGET',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 9,
                              letterSpacing: 0.6,
                              color: mutedText,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: Text(
                            currencyFmt.format(goal.targetAmount),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: primaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          isOverfunded ? 'OVERFUNDED' : 'REMAINING',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 9,
                              letterSpacing: 0.6,
                              color: mutedText,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            isOverfunded
                                ? '+${currencyFmt.format(goal.currentSavedAmount - goal.targetAmount)}'
                                : currencyFmt.format(goal.remainingAmount),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isOverfunded
                                  ? (isDark
                                      ? AppColors.secondaryFixed
                                      : AppColors.secondary)
                                  : goal.isOverdue
                                      ? AppColors.alertCoral
                                      : secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (dailyPace != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.14 : 0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.trending_up, size: 14, color: accent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Save ${currencyFmt.format(dailyPace)}/day to stay on track',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // ---- Inline Quick Actions for non-completed goals ---------------
              if (!goal.isCompleted && (onDeposit != null || onEdit != null)) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (onDeposit != null)
                      FilledButton.icon(
                        key: Key('goal_inline_deposit_${goal.id}'),
                        onPressed: onDeposit,
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: isDark && goal.status == GoalStatus.inProgress
                              ? AppColors.primary
                              : Colors.white,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                        ),
                        icon: const Icon(Icons.add_circle_outline, size: 15),
                        label: const Text(
                          'Add Deposit',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    if (onEdit != null)
                      OutlinedButton.icon(
                        key: Key('goal_inline_edit_${goal.id}'),
                        onPressed: onEdit,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryText,
                          side: BorderSide(color: _borderColor(isDark)),
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 14),
                        label: const Text(
                          'Edit',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ],

              // ---- Completed checkmark / Overdue banner ----------------------
              if (goal.isCompleted) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.emoji_events_rounded, size: 16, color: accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Goal achieved! 🎉',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: accent,
                              ),
                            ),
                            if (goal.isOverfunded)
                              Text(
                                '+${currencyFmt.format(goal.overfundedAmount)} extra saved beyond target',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: accent,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark
                              ? accent.withValues(alpha: 0.18)
                              : AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Completed',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (goal.isOverdue) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.alertCoral.withValues(alpha: 0.16)
                        : AppColors.alertCoralSubtle,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              size: 15, color: AppColors.alertCoral),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Overdue by ${goal.daysOverdue} ${goal.daysOverdue == 1 ? 'day' : 'days'} • ${currencyFmt.format(goal.remainingAmount)} still needed.',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.alertCoral,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (onEdit != null || onDeposit != null) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (onDeposit != null)
                              FilledButton.icon(
                                key: Key('goal_overdue_topup_${goal.id}'),
                                onPressed: onDeposit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.alertCoral,
                                  foregroundColor: Colors.white,
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                ),
                                icon: const Icon(Icons.add_circle_outline,
                                    size: 14),
                                label: const Text('Top Up Now',
                                    style: TextStyle(fontSize: 11)),
                              ),
                            if (onEdit != null)
                              OutlinedButton.icon(
                                key: Key('goal_overdue_extend_${goal.id}'),
                                onPressed: onEdit,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.alertCoral,
                                  side: const BorderSide(
                                      color: AppColors.alertCoral),
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                ),
                                icon: const Icon(Icons.event, size: 14),
                                label: const Text('Extend Date',
                                    style: TextStyle(fontSize: 11)),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Private badge helper --------------------------------------------------
class _Badge extends StatelessWidget {
  final String label;
  final Color textColor;
  final Color bgColor;

  const _Badge({
    required this.label,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}
