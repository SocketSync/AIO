import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finwise_app/providers/currency_provider.dart';
import 'package:finwise_app/utils/currency_formatter.dart';

void main() {
  test('AIO-127: CurrencyFormatter formats supported currencies and falls back cleanly', () {
    expect(CurrencyFormatter.format(1234.5, currency: 'RM'), 'RM 1,234.50');
    expect(CurrencyFormatter.format(99.9, currency: 'usd'), 'USD 99.90');
    expect(CurrencyFormatter.format(50, currency: 'SGD', decimalDigits: 0), 'SGD 50');
    expect(CurrencyFormatter.format(double.nan, currency: 'EUR'), 'EUR 0.00');
    expect(CurrencyFormatter.normalize('INVALID'), 'RM');
    expect(
      CurrencyFormatter.formatSigned(42.5, currency: 'GBP', isPositive: false),
      '-GBP 42.50',
    );
  });

  test('AIO-127: CurrencyProvider persists and resets currency preference', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = CurrencyProvider();
    expect(provider.currency, 'RM');

    await provider.setCurrency('USD');
    expect(provider.currency, 'USD');
    expect(provider.format(12.34), 'USD 12.34');

    final reloaded = CurrencyProvider();
    await reloaded.load();
    expect(reloaded.currency, 'USD');

    reloaded.reset();
    expect(reloaded.currency, 'RM');
  });
}
