import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/finwise_extensions_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/app_update_service.dart';
import '../theme/app_theme.dart';
import 'notifications_center_sheet.dart';
import 'theme_reveal_host.dart';

/// Shared persistent top-right utility controls rendered identically across
/// all primary navigation screens (`Home`, `Goals`, `Insights`, `Profile`):
/// `[Notification] [Theme Toggle] [Profile]`.
class FinWiseTopBarActions extends StatefulWidget {
  final VoidCallback? onProfileTap;
  final bool isProfileActive;
  final Widget? leadingAction;

  const FinWiseTopBarActions({
    super.key,
    this.onProfileTap,
    this.isProfileActive = false,
    this.leadingAction,
  });

  /// Shared unread notification read-IDs state across all primary tabs so
  /// marking read on any screen updates every tab's bell badge immediately.
  static final ValueNotifier<Set<String>> readNotificationIds =
      ValueNotifier<Set<String>>(<String>{});

  /// Shared app update feed populated once by the dashboard/update service.
  static final ValueNotifier<AppUpdateFeed> sharedUpdateFeed =
      ValueNotifier<AppUpdateFeed>(AppUpdateService.defaultFeed);

  static bool _hasLoadedReadIds = false;

  static Future<void> refreshReadNotifications() async {
    final ids = await NotificationsCenterHelper.loadReadIds();
    readNotificationIds.value = ids;
    _hasLoadedReadIds = true;
  }

  static void setSharedUpdateFeed(AppUpdateFeed feed) {
    sharedUpdateFeed.value = feed;
  }

  @override
  State<FinWiseTopBarActions> createState() => _FinWiseTopBarActionsState();
}

class _FinWiseTopBarActionsState extends State<FinWiseTopBarActions> {
  @override
  void initState() {
    super.initState();
    if (!FinWiseTopBarActions._hasLoadedReadIds) {
      FinWiseTopBarActions.refreshReadNotifications();
    }
  }

  T? _maybeWatch<T>(BuildContext context) {
    try {
      return Provider.of<T>(context);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final themeProvider = _maybeWatch<ThemeProvider>(context);
    final isDark = themeProvider?.isDark(context) ??
        (theme.brightness == Brightness.dark);

    final txProvider = _maybeWatch<TransactionProvider>(context);
    final goalProvider = _maybeWatch<SavingsGoalProvider>(context);
    final extProvider = _maybeWatch<FinWiseExtensionsProvider>(context);
    final profileProvider = _maybeWatch<ProfileProvider>(context);

    final double budgetVal =
        (profileProvider != null && profileProvider.monthlyBudget > 0)
            ? profileProvider.monthlyBudget
            : 2500.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.leadingAction != null) ...[
          widget.leadingAction!,
          const SizedBox(width: 4),
        ],
        // 1. Notification Bell with live unread dot
        ValueListenableBuilder<Set<String>>(
          valueListenable: FinWiseTopBarActions.readNotificationIds,
          builder: (context, readIds, _) {
            return ValueListenableBuilder<AppUpdateFeed>(
              valueListenable: FinWiseTopBarActions.sharedUpdateFeed,
              builder: (context, updateFeed, __) {
                final alerts = NotificationsCenterHelper.computeNotifications(
                  transactions: txProvider?.transactions ?? const [],
                  goals: goalProvider?.goals ?? const [],
                  ext: extProvider,
                  monthlyBudget: budgetVal,
                  updateFeed: updateFeed,
                );
                final unreadCount =
                    alerts.where((a) => !readIds.contains(a.id)).length;

                return IconButton(
                  key: const Key('topbar_notifications_btn'),
                  tooltip: 'Notifications',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                  onPressed: () => showNotificationsCenterSheet(
                    context,
                    items: alerts,
                    readIds: readIds,
                    onMarkedRead: FinWiseTopBarActions.refreshReadNotifications,
                    updateFeed: updateFeed,
                  ),
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        Icons.notifications_outlined,
                        color: semantic.accentPrimary,
                        size: 22,
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: AppColors.alertCoral,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
        // 2. Light / Dark Mode Toggle (with GPU circular reveal from button center)
        Builder(
          builder: (toggleBtnCtx) => IconButton(
            key: const Key('topbar_theme_toggle_btn'),
            tooltip: isDark
                ? 'Switch to Soft Light Mode'
                : 'Switch to Soft Dark Mode',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 40,
            ),
            onPressed: themeProvider == null
                ? null
                : () => ThemeRevealHost.transition(
                      context,
                      originContext: toggleBtnCtx,
                      onSwitch: () => themeProvider.toggleTheme(
                        context,
                        instantForReveal: true,
                      ),
                      fallbackSwitch: () => themeProvider.toggleTheme(context),
                      onComplete: themeProvider.clearSkipMaterialLerp,
                    ),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 340),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, anim) => RotationTransition(
                turns: Tween<double>(begin: 0.72, end: 1.0).animate(anim),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.65, end: 1.0).animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                ),
              ),
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                key: ValueKey<bool>(isDark),
                color: isDark ? const Color(0xFFFBBF24) : semantic.accentPrimary,
                size: 21,
              ),
            ),
          ),
        ),
        // 3. Profile Icon Button
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: IconButton(
            key: const Key('topbar_profile_btn'),
            tooltip: 'Profile & Settings',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 40,
            ),
            onPressed: widget.isProfileActive
                ? null
                : (widget.onProfileTap ??
                    () => Navigator.of(context).pushNamed('/profile')),
            icon: Icon(
              widget.isProfileActive
                  ? Icons.account_circle
                  : Icons.account_circle_outlined,
              color: semantic.accentPrimary,
              size: 23,
            ),
          ),
        ),
      ],
    );
  }
}
