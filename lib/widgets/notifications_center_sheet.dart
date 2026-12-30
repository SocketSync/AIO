import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/savings_goal.dart';
import '../models/transaction_record.dart';
import '../providers/finwise_extensions_provider.dart';
import '../theme/app_theme.dart';

class FinWiseNotificationItem {
  final String id;
  final String title;
  final String body;
  final IconData icon;
  final Color color;
  final String? targetRoute;

  const FinWiseNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    this.targetRoute,
  });
}

/// Computes in-app notifications from live ledger, goals, split offsets,
/// and investing state (ported from `notifications-center.js`).
class NotificationsCenterHelper {
  static const String readPrefsKey = 'finwise_read_notifications_v1';

  static List<FinWiseNotificationItem> computeNotifications({
    required List<TransactionRecord> transactions,
    required List<SavingsGoal> goals,
    FinWiseExtensionsProvider? ext,
    double monthlyBudget = 2500.0,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final items = <FinWiseNotificationItem>[];

    // 1. Budget threshold alert
    double monthExpense = 0;
    for (final tx in transactions) {
      if (tx.isExpense && tx.date.year == now.year && tx.date.month == now.month) {
        monthExpense += ext != null ? ext.effectiveExpenseAmount(tx) : tx.amount;
      }
    }
    if (monthlyBudget > 0) {
      final ratio = monthExpense / monthlyBudget;
      if (ratio >= 1.0) {
        items.add(
          FinWiseNotificationItem(
            id: 'budget_exceeded_${now.year}_${now.month}',
            title: 'Monthly budget exceeded',
            body: 'Net expenses (${fmt.format(monthExpense)}) passed your ${fmt.format(monthlyBudget)} budget.',
            icon: Icons.warning_amber_rounded,
            color: AppColors.alertCoral,
            targetRoute: '/budgets',
          ),
        );
      } else if (ratio >= 0.8) {
        items.add(
          FinWiseNotificationItem(
            id: 'budget_warn_${now.year}_${now.month}',
            title: 'Approaching monthly budget (${(ratio * 100).round()}%)',
            body: '${fmt.format(monthExpense)} spent out of ${fmt.format(monthlyBudget)}.',
            icon: Icons.notifications_active_outlined,
            color: const Color(0xFFF59E0B),
            targetRoute: '/budgets',
          ),
        );
      }
    }

    // 2. Pending split / payback reminders
    if (ext != null) {
      double pendingTotal = 0;
      int pendingCount = 0;
      for (final tx in transactions) {
        if (!tx.isExpense) continue;
        final summary = ext.computeTxNetSummary(tx);
        if (summary.pendingFromOthers > 0.01) {
          pendingTotal += summary.pendingFromOthers;
          pendingCount++;
        }
      }
      if (pendingCount > 0) {
        items.add(
          FinWiseNotificationItem(
            id: 'payback_pending_${pendingCount}_${pendingTotal.round()}',
            title: '$pendingCount split expense${pendingCount > 1 ? 's' : ''} awaiting payback',
            body: '${fmt.format(pendingTotal)} remaining from friends.',
            icon: Icons.payments_outlined,
            color: AppColors.primary,
            targetRoute: '/dashboard',
          ),
        );
      }

      // 3. Investing 7PM MYT reminder
      if (ext.holdings.isNotEmpty) {
        items.add(
          FinWiseNotificationItem(
            id: 'investing_eod_${ext.lastSyncedSlot ?? 'pending'}',
            title: 'Investing · 7:00 PM MYT EOD Sync',
            body: ext.lastSyncedSlot == null
                ? '${ext.holdings.length} holdings ready to sync closing prices.'
                : 'Last synced slot: ${ext.lastSyncedSlot}.',
            icon: Icons.candlestick_chart_outlined,
            color: AppColors.secondary,
            targetRoute: '/investing',
          ),
        );
      }
    }

    // 4. Savings goals nearing deadline or near completion
    for (final g in goals) {
      if (g.isCompleted) continue;
      final daysLeft = g.targetDate.difference(DateTime(now.year, now.month, now.day)).inDays;
      if (daysLeft >= 0 && daysLeft <= 14) {
        items.add(
          FinWiseNotificationItem(
            id: 'goal_due_${g.id}_$daysLeft',
            title: 'Goal "${g.goalName}" due in $daysLeft day${daysLeft == 1 ? '' : 's'}',
            body: '${fmt.format(g.remainingAmount)} remaining to reach ${fmt.format(g.targetAmount)}.',
            icon: Icons.savings_outlined,
            color: AppColors.primary,
            targetRoute: '/goals',
          ),
        );
      } else if (g.completionPercentage >= 90) {
        items.add(
          FinWiseNotificationItem(
            id: 'goal_near_${g.id}',
            title: 'Almost there: "${g.goalName}" (${g.completionPercentage.round()}%)',
            body: 'Only ${fmt.format(g.remainingAmount)} left!',
            icon: Icons.emoji_events_outlined,
            color: AppColors.secondary,
            targetRoute: '/goals',
          ),
        );
      }
    }

    return items;
  }

  static Future<Set<String>> loadReadIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(readPrefsKey) ?? const []).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  static Future<void> markAllRead(Iterable<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = (prefs.getStringList(readPrefsKey) ?? const []).toSet();
      existing.addAll(ids);
      await prefs.setStringList(readPrefsKey, existing.toList());
    } catch (_) {}
  }
}

Future<void> showNotificationsCenterSheet(
  BuildContext context, {
  required List<FinWiseNotificationItem> items,
  required Set<String> readIds,
  required VoidCallback onMarkedRead,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.notifications_outlined, color: AppColors.primary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Notifications', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  ),
                  if (items.isNotEmpty)
                    TextButton(
                      onPressed: () async {
                        await NotificationsCenterHelper.markAllRead(items.map((e) => e.id));
                        onMarkedRead();
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Mark all read'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      Icon(Icons.check_circle_outline, size: 36, color: AppColors.secondary),
                      SizedBox(height: 8),
                      Text('You are all caught up!', style: TextStyle(color: AppColors.textMuted)),
                    ],
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 380),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final n = items[idx];
                      final isUnread = !readIds.contains(n.id);
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: n.color.withValues(alpha: 0.14),
                          child: Icon(n.icon, color: n.color, size: 20),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                n.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isUnread ? FontWeight.bold : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (isUnread)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(color: AppColors.alertCoral, shape: BoxShape.circle),
                              ),
                          ],
                        ),
                        subtitle: Text(n.body, style: const TextStyle(fontSize: 11.5)),
                        onTap: () {
                          Navigator.pop(ctx);
                          if (n.targetRoute != null) {
                            Navigator.of(context).pushNamed(n.targetRoute!);
                          }
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
