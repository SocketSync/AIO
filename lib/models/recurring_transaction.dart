import 'transaction_record.dart';

/// Supported recurrence cadences for recurring transactions (AIO-164).
enum RecurrenceFrequency {
  daily,
  weekly,
  monthly,
  yearly,
}

extension RecurrenceFrequencyX on RecurrenceFrequency {
  String get label {
    switch (this) {
      case RecurrenceFrequency.daily:
        return 'Daily';
      case RecurrenceFrequency.weekly:
        return 'Weekly';
      case RecurrenceFrequency.monthly:
        return 'Monthly';
      case RecurrenceFrequency.yearly:
        return 'Yearly';
    }
  }

  /// Approximate multiplier for estimating monthly recurring spend.
  double get monthlyMultiplier {
    switch (this) {
      case RecurrenceFrequency.daily:
        return 30.0;
      case RecurrenceFrequency.weekly:
        return 4.33;
      case RecurrenceFrequency.monthly:
        return 1.0;
      case RecurrenceFrequency.yearly:
        return 1.0 / 12.0;
    }
  }

  /// Computes the next occurrence strictly after [from], clamping end-of-month
  /// dates (e.g. Jan 31 -> Feb 28/29).
  DateTime nextOccurrenceAfter(DateTime from) {
    final normalized = DateTime(from.year, from.month, from.day);
    switch (this) {
      case RecurrenceFrequency.daily:
        return normalized.add(const Duration(days: 1));
      case RecurrenceFrequency.weekly:
        return normalized.add(const Duration(days: 7));
      case RecurrenceFrequency.monthly:
        return _addMonthsClamped(normalized, 1);
      case RecurrenceFrequency.yearly:
        return _addMonthsClamped(normalized, 12);
    }
  }

  static DateTime _addMonthsClamped(DateTime date, int monthsToAdd) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + monthsToAdd;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay =
        date.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : date.day;
    return DateTime(targetYear, targetMonth, clampedDay);
  }
}

/// Scheduled recurring income or expense rule (AIO-164).
class RecurringTransaction {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final RecurrenceFrequency frequency;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final String? notes;
  final DateTime? lastLoggedDate;

  const RecurringTransaction({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.frequency,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    this.notes,
    this.lastLoggedDate,
  });

  /// Returns the next due date based on [lastLoggedDate] or [startDate].
  DateTime get nextDueDate {
    if (lastLoggedDate != null) {
      return frequency.nextOccurrenceAfter(lastLoggedDate!);
    }
    return DateTime(startDate.year, startDate.month, startDate.day);
  }

  /// Whether this rule is active and due on or before [referenceDate].
  bool isDueAt(DateTime referenceDate) {
    if (!isActive) return false;
    final ref =
        DateTime(referenceDate.year, referenceDate.month, referenceDate.day);
    if (endDate != null) {
      final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
      if (ref.isAfter(end)) return false;
    }
    final due = nextDueDate;
    return !due.isAfter(ref);
  }

  RecurringTransaction copyWith({
    String? id,
    String? userId,
    String? title,
    double? amount,
    TransactionType? type,
    String? categoryId,
    RecurrenceFrequency? frequency,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    bool? isActive,
    String? notes,
    bool clearNotes = false,
    DateTime? lastLoggedDate,
  }) {
    return RecurringTransaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      isActive: isActive ?? this.isActive,
      notes: clearNotes ? null : (notes ?? this.notes),
      lastLoggedDate: lastLoggedDate ?? this.lastLoggedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'amount': amount,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'category_id': categoryId,
      'frequency': frequency.name,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'is_active': isActive,
      'notes': notes,
      'last_logged_date': lastLoggedDate?.toIso8601String(),
    };
  }

  factory RecurringTransaction.fromJson(Map<String, dynamic> json) {
    final freqName = (json['frequency'] ?? 'monthly').toString();
    final frequency = RecurrenceFrequency.values.firstWhere(
      (f) => f.name == freqName,
      orElse: () => RecurrenceFrequency.monthly,
    );
    return RecurringTransaction(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      type: json['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      categoryId: (json['category_id'] ?? 'other').toString(),
      frequency: frequency,
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'] as String)
          : DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.tryParse(json['end_date'] as String)
          : null,
      isActive: json['is_active'] as bool? ?? true,
      notes: json['notes'] as String?,
      lastLoggedDate: json['last_logged_date'] != null
          ? DateTime.tryParse(json['last_logged_date'] as String)
          : null,
    );
  }
}
