import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/savings_goal.dart';
import '../models/transaction_record.dart';
import '../providers/finwise_extensions_provider.dart';
import '../services/app_update_service.dart';
import '../theme/app_theme.dart';

class FinWiseNotificationItem {
  final String id;
  final String title;
  final String body;
  final IconData icon;
  final Color color;
  final String? targetRoute;
  final List<String> details;
  final String? badgeLabel;
  final String? actionUrl;
  final AppUpdateEntry? updateEntry;

  const FinWiseNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    this.targetRoute,
    this.details = const [],
    this.badgeLabel,
    this.actionUrl,
    this.updateEntry,
  });
}

/// Computes in-app notifications from live ledger, goals, split offsets,
/// investing state, and Beta/release update notes (shared across Web & App).
class NotificationsCenterHelper {
  static const String readPrefsKey = 'finwise_read_notifications_v1';

  static List<FinWiseNotificationItem> computeNotifications({
    required List<TransactionRecord> transactions,
    required List<SavingsGoal> goals,
    FinWiseExtensionsProvider? ext,
    double monthlyBudget = 2500.0,
    AppUpdateFeed? updateFeed,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final items = <FinWiseNotificationItem>[];

    // 0. App release notes & newer/mandatory beta update alerts (Web & Mobile)
    if (updateFeed != null) {
      final latest = updateFeed.latestEntry;
      final mustUpdate = updateFeed.requiresMandatoryUpdate;
      final skipLatestId =
          ((mustUpdate || updateFeed.hasNewerUpdate) && latest != null)
              ? latest.id
              : null;
      if (mustUpdate && latest != null) {
        items.add(
          FinWiseNotificationItem(
            id: 'app_update_required_${updateFeed.minSupportedBuildNumber}',
            title: 'Update Required: ${updateFeed.latestVersion}',
            body:
                'This beta build is no longer supported. Please update to ${updateFeed.latestVersion}.',
            icon: Icons.security_update_warning_rounded,
            color: AppColors.alertCoral,
            badgeLabel: 'REQUIRED',
            details: latest.highlights,
            actionUrl: updateFeed.ipaDownloadPage,
            updateEntry: latest,
          ),
        );
      } else if (updateFeed.hasNewerUpdate && latest != null) {
        items.add(
          FinWiseNotificationItem(
            id: 'app_update_available_${updateFeed.latestBuildNumber}',
            title: 'New Update Available: ${updateFeed.latestVersion}',
            body: latest.summary,
            icon: Icons.system_update_rounded,
            color: AppColors.secondary,
            badgeLabel: 'NEW',
            details: latest.highlights,
            actionUrl: updateFeed.ipaDownloadPage,
            updateEntry: latest,
          ),
        );
      }
      for (final entry in updateFeed.updates.take(5)) {
        if (skipLatestId != null && entry.id == skipLatestId) continue;
        items.add(
          FinWiseNotificationItem(
            id: 'release_note_${entry.id}',
            title: entry.title,
            body: entry.summary,
            icon: Icons.new_releases_outlined,
            color: AppColors.primary,
            badgeLabel: entry.version,
            details: entry.highlights,
            actionUrl: updateFeed.ipaDownloadPage,
            updateEntry: entry,
          ),
        );
      }
    }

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

  static Future<void> markRead(String id) async {
    await markAllRead([id]);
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

/// Shows detailed release notes, installed vs latest Beta version status, and
/// a one-tap copy button for the latest `.ipa` download page.
Future<void> showAppUpdateDetailsDialog(
  BuildContext context, {
  required AppUpdateEntry entry,
  AppUpdateFeed? feed,
}) async {
  final latestVersion = feed?.latestVersion ?? entry.version;
  final mustUpdate = feed?.requiresMandatoryUpdate ?? false;
  final hasUpdate = mustUpdate || (feed?.hasNewerUpdate ?? false);
  final downloadUrl = feed?.ipaDownloadPage ?? AppUpdateService.defaultDownloadPage;

  await showDialog<void>(
    context: context,
    builder: (dialogCtx) {
      final isDark = Theme.of(dialogCtx).brightness == Brightness.dark;
      final mutedColor = isDark ? AppColors.darkTextMuted : AppColors.textMuted;
      final statusColor = mustUpdate
          ? AppColors.alertCoral
          : (hasUpdate ? const Color(0xFFD97706) : AppColors.secondary);
      final statusBg = mustUpdate
          ? AppColors.alertCoralSubtle
          : (hasUpdate
              ? (isDark ? const Color(0xFF78350F).withValues(alpha: 0.4) : const Color(0xFFFEF3C7))
              : (isDark ? const Color(0xFF064E3B).withValues(alpha: 0.4) : AppColors.growthMintSubtle));

      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              hasUpdate ? Icons.system_update_rounded : Icons.new_releases_outlined,
              color: hasUpdate ? const Color(0xFFD97706) : AppColors.primary,
              size: 22,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                entry.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      entry.version,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  if (entry.date.isNotEmpty)
                    Text(
                      entry.date,
                      style: TextStyle(fontSize: 11.5, color: mutedColor),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Installed: ${AppUpdateService.currentVersion} · Latest: $latestVersion',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mustUpdate
                          ? 'Update required — please install $latestVersion'
                          : (hasUpdate
                              ? 'Update available (download latest .ipa)'
                              : 'Up to date'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (entry.summary.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  entry.summary,
                  style: const TextStyle(fontSize: 12.5, height: 1.4),
                ),
              ],
              if (entry.highlights.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  "What's New",
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                ...entry.highlights.map(
                  (bullet) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 5),
                          child: Icon(Icons.circle, size: 6, color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            bullet,
                            style: const TextStyle(fontSize: 12, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: downloadUrl));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('IPA download link copied'),
                  backgroundColor: AppColors.secondary,
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: const Text('Copy IPA Link'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

Future<void> showNotificationsCenterSheet(
  BuildContext context, {
  required List<FinWiseNotificationItem> items,
  required Set<String> readIds,
  required VoidCallback onMarkedRead,
  String? appVersionLabel,
  AppUpdateFeed? updateFeed,
}) async {
  final versionBadge = appVersionLabel ?? AppUpdateService.currentVersion;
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
                  const Text(
                    'Notifications',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      versionBadge,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const Spacer(),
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
                            if (n.badgeLabel != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: n.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  n.badgeLabel!,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: n.color,
                                  ),
                                ),
                              ),
                            ],
                            if (isUnread) ...[
                              const SizedBox(width: 6),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(color: AppColors.alertCoral, shape: BoxShape.circle),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(n.body, style: const TextStyle(fontSize: 11.5)),
                        onTap: () async {
                          final hasDetails = n.details.isNotEmpty || n.updateEntry != null;
                          if (hasDetails) {
                            await NotificationsCenterHelper.markRead(n.id);
                            onMarkedRead();
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (!context.mounted) return;
                            final entry = n.updateEntry ??
                                AppUpdateEntry(
                                  id: n.id,
                                  version: n.badgeLabel ?? versionBadge,
                                  buildNumber: AppUpdateService.currentBuildNumber,
                                  date: '',
                                  title: n.title,
                                  summary: n.body,
                                  highlights: n.details,
                                );
                            await showAppUpdateDetailsDialog(
                              context,
                              entry: entry,
                              feed: updateFeed,
                            );
                            return;
                          }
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
