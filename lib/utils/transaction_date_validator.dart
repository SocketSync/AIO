/// AIO-161: Shared date boundary validation for Add/Edit Transaction forms.
class TransactionDateValidator {
  TransactionDateValidator._();

  static final DateTime minDate = DateTime(2000, 1, 1);

  static DateTime get maxDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static String? validate(DateTime? date) {
    if (date == null) return 'Please select a valid transaction date.';
    final normalized = DateTime(date.year, date.month, date.day);
    final today = maxDate;
    if (normalized.isAfter(today)) {
      return 'Future dates beyond today are not allowed.';
    }
    if (normalized.isBefore(minDate)) {
      return 'Date cannot be earlier than Jan 1, 2000.';
    }
    return null;
  }
}
