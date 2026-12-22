import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/error_mapper.dart';

/// Full-screen page-level loader shown while the app boots or a route loads,
/// preventing blank white flashes. Mirrors the HTML `.fw-loading-page`.
class AppLoadingPage extends StatelessWidget {
  /// Optional short status message displayed under the spinner (e.g. "Loading...").
  final String? message;

  const AppLoadingPage({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: 'Loading',
              liveRegion: true,
              child: const SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 16),
              Semantics(
                label: message!,
                liveRegion: true,
                child: Text(
                  message!,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact inline spinner for card-level loading or list pagination.
/// Mirrors the HTML `.fw-loading-inline`.
class AppLoadingInline extends StatelessWidget {
  /// Optional short status message shown beside the spinner.
  final String? message;
  final double size;
  final Color? color;

  const AppLoadingInline({
    super.key,
    this.message,
    this.size = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: 'Loading',
          liveRegion: true,
          child: SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(
                color ?? AppColors.primary,
              ),
            ),
          ),
        ),
        if (message != null) ...[
          const SizedBox(width: 8),
          Semantics(
            label: message!,
            liveRegion: true,
            child: Text(
              message!,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Blocking overlay loader for form submissions. Renders a semi-transparent
/// backdrop with a spinner that blocks repeated clicks (prevents double
/// submission) while [isBlocking] is true.
class AppBlockingOverlay extends StatelessWidget {
  final Widget child;
  final bool isBlocking;
  final String? message;

  const AppBlockingOverlay({
    super.key,
    required this.child,
    required this.isBlocking,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isBlocking) ...[
          ModalBarrier(
            color: AppColors.surface.withValues(alpha: 0.6),
            dismissible: false,
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      label: 'Processing, please wait',
                      liveRegion: true,
                      child: const SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        label: message!,
                        liveRegion: true,
                        child: Text(
                          message!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Full-screen error view: icon + user-friendly title & message (never raw
/// stack traces or status codes) plus a Retry button bound to [onRetry].
/// Mirrors the HTML `.fw-error-page`.
class AppErrorPage extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;
  final IconData? icon;
  final String retryLabel;

  const AppErrorPage({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
    this.icon,
    this.retryLabel = 'Retry',
  });

  AppErrorPage.fromError({
    super.key,
    required AppErrorInfo info,
    required this.onRetry,
    this.retryLabel = 'Retry',
  })  : title = info.title,
        message = info.message,
        icon = info.icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: title,
                liveRegion: true,
                child: Icon(
                  icon ?? Icons.error_outline,
                  size: 64,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                label: title,
                liveRegion: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                label: message,
                liveRegion: true,
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                  ),
                ),
                child: Text(retryLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Inline error banner shown inside a card/section without hiding the rest of
/// the screen. Optional [onRetry] re-triggers the failed operation.
/// Mirrors the HTML `.fw-error-banner`.
class AppErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final bool dismissible;
  final ValueChanged<bool>? onDismissed;

  const AppErrorBanner({
    super.key,
    required this.message,
    this.onRetry,
    this.dismissible = true,
    this.onDismissed,
  });

  AppErrorBanner.fromError({
    super.key,
    required AppErrorInfo info,
    this.onRetry,
    this.dismissible = true,
    this.onDismissed,
  })  : message = info.message;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      const Icon(Icons.error_outline, color: AppColors.error, size: 20),
      const SizedBox(width: 10),
      Expanded(
        child: Semantics(
          label: message,
          liveRegion: true,
          child: Text(
            message,
            style: const TextStyle(fontSize: 12, color: AppColors.onSurface),
          ),
        ),
      ),
      if (onRetry != null) ...[
        const SizedBox(width: 8),
        TextButton(
          onPressed: onRetry,
          child: const Text('Retry', style: TextStyle(fontSize: 12)),
        ),
      ],
      if (dismissible) ...[
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.close, size: 18, color: AppColors.textMuted),
          tooltip: 'Dismiss',
          onPressed: () => onDismissed?.call(true),
          constraints: const BoxConstraints(),
          padding: EdgeInsets.zero,
        ),
      ],
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.alertCoralSubtle,
        border: Border.all(color: AppColors.error.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }
}

/// Non-blocking toast / snackbar helper for action failures (e.g. failed
/// save/delete). Mirrors the HTML `FWFeedback.toast()` helper.
class AppToast {
  AppToast._();

  static void show(BuildContext context, String message,
      {bool isError = false, bool isSuccess = false, Duration? duration}) {
    showMessenger(ScaffoldMessenger.of(context), message,
        isError: isError, isSuccess: isSuccess, duration: duration);
  }

  static void showMessenger(
    ScaffoldMessengerState messenger,
    String message, {
    bool isError = false,
    bool isSuccess = false,
    Duration? duration,
  }) {
    Color background;
    IconData icon;
    if (isSuccess) {
      background = AppColors.secondary;
      icon = Icons.check_circle;
    } else if (isError) {
      background = AppColors.error;
      icon = Icons.error_outline;
    } else {
      background = AppColors.primary;
      icon = Icons.info_outline;
    }
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  label: message,
                  liveRegion: true,
                  child: Text(message,
                      style: const TextStyle(fontSize: 13, color: Colors.white)),
                ),
              ),
            ],
          ),
          backgroundColor: background,
          behavior: SnackBarBehavior.floating,
          duration: duration ?? const Duration(seconds: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
          ),
        ),
      );
  }

  static void error(BuildContext context, String message, {Duration? duration}) {
    show(context, message, isError: true, duration: duration);
  }

  static void success(BuildContext context, String message, {Duration? duration}) {
    show(context, message, isSuccess: true, duration: duration);
  }

  static void info(BuildContext context, String message, {Duration? duration}) {
    show(context, message, duration: duration);
  }
}
