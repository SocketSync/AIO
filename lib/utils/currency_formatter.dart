import 'package:intl/intl.dart';

const Map<String, List<dynamic>> _currencyMeta = {
  'MYR': ['RM', 2],
  'USD': ['\$', 2],
  'SGD': ['S\$', 2],
  'EUR': ['\u20AC', 2],
  'GBP': ['\u00A3', 2],
  'JPY': ['\u00A5', 0],
};

String formatCurrency(dynamic amount, [dynamic currency]) {
  final code = (currency == null ? 'MYR' : currency.toString().trim().toUpperCase());
  final meta = _currencyMeta[code] ?? _currencyMeta['MYR']!;
  final symbol = meta[0] as String;
  final decimals = meta[1] as int;

  double value = 0;
  if (amount is num) {
    value = amount.toDouble();
  } else if (amount is String) {
    value = double.tryParse(amount.trim()) ?? 0;
  }
  if (value.isNaN || value.isInfinite) value = 0;

  final pattern = decimals == 0 ? '#,##0' : '#,##0.${'0' * decimals}';
  final fmt = NumberFormat(pattern, 'en_US');
  if (value == 0) value = 0;
  final absVal = value.abs();
  final formatted = fmt.format(absVal);
  final sign = value < 0 && absVal > 0 ? '-' : '';
  return '$sign$symbol $formatted';
}
