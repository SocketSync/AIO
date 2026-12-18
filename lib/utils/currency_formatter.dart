import 'package:intl/intl.dart';

/// AIO-185: Centralized currency formatting utility for FinWise Flutter screens.
/// Supports `RM 1,234.50`, signed amounts (`+RM` / `-RM`), compact notation,
/// and safe `null`/`NaN` handling.
class CurrencyFormatter {
  CurrencyFormatter._();

  static const Map<String, String> _symbols = {
    'MYR': 'RM',
    'RM': 'RM',
    'USD': '\$',
    'SGD': 'S\$',
    'EUR': '€',
    'GBP': '£',
    'JPY': '¥',
    'AUD': 'A\$',
  };

  static String resolveSymbol(String? currency) {
    final key = (currency ?? 'MYR').trim().toUpperCase();
    return _symbols[key] ?? (key.isEmpty ? 'RM' : key);
  }

  static String format(
    num? amount, {
    String currency = 'MYR',
    bool signed = false,
    bool compact = false,
    int decimals = 2,
  }) {
    final raw = (amount == null || amount.isNaN || amount.isInfinite)
        ? 0.0
        : amount.toDouble();
    final isNeg = raw < 0;
    final absVal = raw.abs();
    final symbol = resolveSymbol(currency);
    final signPrefix = isNeg ? '-' : (signed && absVal > 0 ? '+' : '');

    if (compact && absVal >= 1000) {
      if (absVal >= 1000000) {
        final v = (absVal / 1000000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
        return '$signPrefix$symbol ${v}M';
      }
      final v = (absVal / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
      return '$signPrefix$symbol ${v}K';
    }

    final pattern = decimals > 0 ? '#,##0.${'0' * decimals}' : '#,##0';
    final formatted = NumberFormat(pattern, 'en_US').format(absVal);
    return '$signPrefix$symbol $formatted';
  }
}
