import 'package:intl/intl.dart';

/// Centralized, timezone-aware date/time formatting utilities (AIO-195).
///
/// Always converts UTC [DateTime] instances to local device time before
/// formatting and falls back gracefully if an Intl locale has not been
/// explicitly initialized.
class AppDateTimeFormatter {
  AppDateTimeFormatter._();

  /// Normalizes UTC timestamps to local wall-clock time for display.
  static DateTime toLocalDisplay(DateTime dateTime) =>
      dateTime.isUtc ? dateTime.toLocal() : dateTime;

  static String _formatSafely(
    String pattern,
    DateTime dateTime, {
    String? locale,
  }) {
    final local = toLocalDisplay(dateTime);
    if (locale != null && locale.trim().isNotEmpty) {
      try {
        return DateFormat(pattern, locale).format(local);
      } catch (_) {
        // Fall back to default Intl locale when specific locale data is unloaded.
      }
    }
    return DateFormat(pattern).format(local);
  }

  /// Numeric day-first date (`dd/MM/yyyy`) standard for Malaysia & SEA users.
  static String formatShortDate(DateTime dateTime, {String? locale}) =>
      _formatSafely('dd/MM/yyyy', dateTime, locale: locale);

  /// Unambiguous medium date (`d MMM yyyy`, e.g. `19 Dec 2026`).
  static String formatMediumDate(DateTime dateTime, {String? locale}) =>
      _formatSafely('d MMM yyyy', dateTime, locale: locale);

  /// Full date for screen readers and semantic labels (`MMMM d, yyyy`).
  static String formatLongDate(DateTime dateTime, {String? locale}) =>
      _formatSafely('MMMM d, yyyy', dateTime, locale: locale);

  /// Month and year header (`MMMM yyyy`, e.g. `December 2026`).
  static String formatMonthYear(DateTime dateTime, {String? locale}) =>
      _formatSafely('MMMM yyyy', dateTime, locale: locale);

  /// Compact date + 12-hour local timestamp (`d MMM yyyy, h:mm a`).
  static String formatDateTime(DateTime dateTime, {String? locale}) =>
      _formatSafely('d MMM yyyy, h:mm a', dateTime, locale: locale);

  /// Canonical ISO-8601 date-only string (`yyyy-MM-dd`) for APIs & DB payloads.
  static String formatIsoDateOnly(DateTime dateTime) =>
      DateFormat('yyyy-MM-dd').format(toLocalDisplay(dateTime));

  /// Relative day label (`Today`, `Yesterday`, or `d MMM yyyy`).
  static String formatRelativeDay(
    DateTime dateTime, {
    DateTime? now,
    String? locale,
  }) {
    final local = toLocalDisplay(dateTime);
    final ref = toLocalDisplay(now ?? DateTime.now());
    final targetDay = DateTime(local.year, local.month, local.day);
    final refDay = DateTime(ref.year, ref.month, ref.day);
    final diffDays = refDay.difference(targetDay).inDays;

    if (diffDays == 0) return 'Today';
    if (diffDays == 1) return 'Yesterday';
    return formatMediumDate(local, locale: locale);
  }
}
