import 'package:finwise_app/utils/date_time_formatter.dart';
import 'package:finwise_app/utils/transaction_date_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-195: Date & time localization and formatting', () {
    test('toLocalDisplay converts UTC timestamps to local wall-clock time', () {
      final utc = DateTime.utc(2026, 12, 18, 16, 30);
      final local = AppDateTimeFormatter.toLocalDisplay(utc);
      expect(local.isUtc, isFalse);
      expect(local, utc.toLocal());
    });

    test('formats short, medium, long, month-year, and ISO date-only strings', () {
      final dt = DateTime(2026, 2, 28, 14, 5);
      expect(AppDateTimeFormatter.formatShortDate(dt), '28/02/2026');
      expect(AppDateTimeFormatter.formatMediumDate(dt), '28 Feb 2026');
      expect(AppDateTimeFormatter.formatLongDate(dt), 'February 28, 2026');
      expect(AppDateTimeFormatter.formatMonthYear(dt), 'February 2026');
      expect(AppDateTimeFormatter.formatIsoDateOnly(dt), '2026-02-28');
      expect(AppDateTimeFormatter.formatDateTime(dt), '28 Feb 2026, 2:05 PM');
    });

    test('formatRelativeDay handles Today, Yesterday, leap days, and uninitialized locale fallback', () {
      final now = DateTime(2024, 3, 1, 10, 0);
      expect(
        AppDateTimeFormatter.formatRelativeDay(
          DateTime(2024, 3, 1, 23, 59),
          now: now,
        ),
        'Today',
      );
      expect(
        AppDateTimeFormatter.formatRelativeDay(
          DateTime(2024, 2, 29, 8, 0),
          now: now,
        ),
        'Yesterday',
      );
      expect(
        AppDateTimeFormatter.formatRelativeDay(
          DateTime(2024, 2, 28),
          now: now,
          locale: 'ms_MY', // safely falls back when locale data is not loaded
        ),
        '28 Feb 2024',
      );
    });

    test('TransactionDateValidator enforces 2000-01-01 to today boundaries', () {
      expect(TransactionDateValidator.validate(null), isNotNull);
      expect(
        TransactionDateValidator.validate(DateTime(1999, 12, 31)),
        isNotNull,
      );
      expect(
        TransactionDateValidator.validate(
          DateTime.now().add(const Duration(days: 2)),
        ),
        isNotNull,
      );
      expect(TransactionDateValidator.validate(DateTime.now()), isNull);
    });
  });
}
