import 'package:flutter/material.dart';

/// Classification of user-facing errors used by [ErrorMapper] so that both
/// Flutter and HTML surfaces render consistent, friendly copy.
enum AppErrorType {
  network,
  unauthorized,
  forbidden,
  notFound,
  serverError,
  generic,
}

/// Friendly copy + icon for a mapped error.
class AppErrorInfo {
  final AppErrorType type;
  final String title;
  final String message;
  final IconData icon;

  const AppErrorInfo({
    required this.type,
    required this.title,
    required this.message,
    required this.icon,
  });
}

/// Maps raw errors (Supabase, HTTP, Dart exceptions) into consistent,
/// user-friendly English copy without exposing stack traces, status codes or
/// JSON dumps. Mirrors the HTML [mapErrorMessage] helper in
/// `js/global-feedback.js` for dual-platform parity.
class ErrorMapper {
  /// Map any [error] into an [AppErrorInfo] with friendly title/message/icon.
  ///
  /// [defaultTitle] and [defaultMessage] override the fallback copy for the
  /// generic case. Pass the original error through so network/offline,
  /// timeout, 401/403, 404 and 5xx conditions are detected from its message.
  static AppErrorInfo mapError(Object error,
      {String? defaultTitle, String? defaultMessage}) {
    final message = error.toString().toLowerCase();

    if (_isNetworkError(message)) {
      return const AppErrorInfo(
        type: AppErrorType.network,
        title: 'You\'re offline',
        message:
            'Please check your internet connection and try again.',
        icon: Icons.wifi_off,
      );
    }

    if (_isAuthError(message)) {
      return const AppErrorInfo(
        type: AppErrorType.unauthorized,
        title: 'Session expired',
        message: 'Please sign in again to continue.',
        icon: Icons.logout,
      );
    }

    if (_isForbiddenError(message)) {
      return const AppErrorInfo(
        type: AppErrorType.forbidden,
        title: 'Not authorized',
        message: "You don't have permission to perform this action.",
        icon: Icons.lock_outline,
      );
    }

    if (_isNotFoundError(message)) {
      return const AppErrorInfo(
        type: AppErrorType.notFound,
        title: 'Not found',
        message: 'The requested item could not be found.',
        icon: Icons.block,
      );
    }

    if (_isServerError(message)) {
      return const AppErrorInfo(
        type: AppErrorType.serverError,
        title: 'Server error',
        message:
            'Our servers are temporarily unavailable. Please try again later.',
        icon: Icons.cloud_off,
      );
    }

    return AppErrorInfo(
      type: AppErrorType.generic,
      title: defaultTitle ?? 'Something went wrong',
      message: defaultMessage ?? 'Please try again.',
      icon: Icons.error_outline,
    );
  }

  static bool _isNetworkError(String message) =>
      message.contains('network') ||
      message.contains('offline') ||
      message.contains('timeout') ||
      message.contains('timed out') ||
      message.contains('socket') ||
      message.contains('connection') ||
      message.contains('unreachable') ||
      message.contains('host') ||
      message.contains('NoAddress');

  static bool _isAuthError(String message) =>
      message.contains('401') ||
      message.contains('unauthorized') ||
      message.contains('invalid_grant') ||
      message.contains('session') ||
      message.contains('expired');

  static bool _isForbiddenError(String message) =>
      message.contains('403') || message.contains('forbidden');

  static bool _isNotFoundError(String message) =>
      message.contains('404') || message.contains('not found');

  static bool _isServerError(String message) =>
      message.contains('500') ||
      message.contains('502') ||
      message.contains('503') ||
      message.contains('504') ||
      message.contains('server error') ||
      message.contains('internal server');
}
