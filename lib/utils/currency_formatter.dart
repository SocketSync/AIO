import 'package:intl/intl.dart';

/// Centralized currency formatting utility for FinWise (AIO-127).
class CurrencyFormatter {
  static const String defaultCurrency = 'RM';

  static const List<String> supportedCurrencies = <String>[
    'RM',
    'USD',
    'SGD',
    'EUR',
    'GBP',
  ];

  static const Map<String, String> currencyLabels = <String, String>{
    'RM': 'Malaysian Ringgit (RM)',
    'USD': 'US Dollar (USD)',
    'SGD': 'Singapore Dollar (SGD)',
    'EUR': 'Euro (EUR)',
    'GBP': 'British Pound (GBP)',
  };

  /// Normalizes unknown or empty currency codes to [defaultCurrency].
  static String normalize(String? code) {
    final upper = (code ?? '').trim().toUpperCase();
    if (supportedCurrencies.contains(upper)) {
      return upper;
    }
    return defaultCurrency;
  }

  /// Formats [amount] with grouping separators and the active [currency] prefix.
  static String format(
    double amount, {
    String? currency,
    int decimalDigits = 2,
  }) {
    final safeAmount =
        amount.isNaN || amount.isInfinite ? 0.0 : amount;
    final code = normalize(currency);
    final numberFormat = NumberFormat.currency(
      symbol: '$code ',
      decimalDigits: decimalDigits,
    );
    return numberFormat.format(safeAmount);
  }

  /// Formats a signed amount (`+RM 100.00` or `-RM 50.00`).
  static String formatSigned(
    double amount, {
    String? currency,
    bool isPositive = true,
    int decimalDigits = 2,
  }) {
    final sign = isPositive ? '+' : '-';
    return '$sign${format(amount.abs(), currency: currency, decimalDigits: decimalDigits)}';
  }
}
