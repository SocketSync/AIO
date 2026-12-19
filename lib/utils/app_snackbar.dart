import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Semantic visual variants supported by [AppFeedbackService] (AIO-194).
enum FeedbackVariant {
  success,
  error,
  warning,
  info,
}

/// Visual styling metadata for a [FeedbackVariant].
class AppSnackbarStyle {
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData icon;

  const AppSnackbarStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.icon,
  });

  static AppSnackbarStyle forVariant(FeedbackVariant variant) {
    switch (variant) {
      case FeedbackVariant.success:
        return const AppSnackbarStyle(
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
          icon: Icons.check_circle_outline,
        );
      case FeedbackVariant.error:
        return const AppSnackbarStyle(
          backgroundColor: AppColors.alertCoral,
          foregroundColor: Colors.white,
          icon: Icons.error_outline,
        );
      case FeedbackVariant.warning:
        return const AppSnackbarStyle(
          backgroundColor: Color(0xFFD97706),
          foregroundColor: Colors.white,
          icon: Icons.warning_amber_rounded,
        );
      case FeedbackVariant.info:
        return const AppSnackbarStyle(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: Icons.info_outline,
        );
    }
  }
}

/// Centralized app-wide floating snackbar/toast utility providing consistent
/// icons, contrast, deduplication, and optional action triggers (AIO-194).
class AppFeedbackService {
  static SnackBar buildSnackBar({
    required String message,
    FeedbackVariant variant = FeedbackVariant.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final style = AppSnackbarStyle.forVariant(variant);
    return SnackBar(
      duration: duration,
      behavior: SnackBarBehavior.floating,
      backgroundColor: style.backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: Row(
        children: [
          Icon(style.icon, color: style.foregroundColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: style.foregroundColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      action: (actionLabel != null && onAction != null)
          ? SnackBarAction(
              label: actionLabel,
              textColor: style.foregroundColor,
              onPressed: onAction,
            )
          : null,
    );
  }

  /// Displays a floating snackbar after clearing any previous visible one.
  static void show(
    BuildContext context, {
    required String message,
    FeedbackVariant variant = FeedbackVariant.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      buildSnackBar(
        message: message,
        variant: variant,
        duration: duration,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }

  static void success(BuildContext context, String message) =>
      show(context, message: message, variant: FeedbackVariant.success);

  static void error(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) =>
      show(
        context,
        message: message,
        variant: FeedbackVariant.error,
        duration: const Duration(seconds: 4),
        actionLabel: actionLabel,
        onAction: onAction,
      );

  static void warning(BuildContext context, String message) =>
      show(context, message: message, variant: FeedbackVariant.warning);

  static void info(BuildContext context, String message) =>
      show(context, message: message, variant: FeedbackVariant.info);
}
