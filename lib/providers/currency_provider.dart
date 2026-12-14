import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';
import '../utils/currency_formatter.dart';

/// Global state holder for the authenticated user's preferred display currency
/// persisted in both local storage and Supabase `profiles.currency` (AIO-127).
class CurrencyProvider extends ChangeNotifier {
  static const String prefKey = 'profile_currency_preference';

  String _currency = CurrencyFormatter.defaultCurrency;
  bool _loaded = false;

  String get currency => _currency;
  bool get isLoaded => _loaded;

  String format(double amount, {int decimalDigits = 2}) =>
      CurrencyFormatter.format(
        amount,
        currency: _currency,
        decimalDigits: decimalDigits,
      );

  /// Safely watches the active currency from [CurrencyProvider] in [context],
  /// falling back to [CurrencyFormatter.defaultCurrency] when isolated in tests.
  static String activeCurrency(BuildContext context, {bool listen = true}) {
    try {
      return Provider.of<CurrencyProvider>(context, listen: listen).currency;
    } on ProviderNotFoundException {
      return CurrencyFormatter.defaultCurrency;
    }
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currency = CurrencyFormatter.normalize(prefs.getString(prefKey));
    } catch (_) {
      _currency = CurrencyFormatter.defaultCurrency;
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  /// Updates the active currency immediately and persists to SharedPreferences
  /// (and optionally Supabase `profiles.currency` when [userId] is provided).
  Future<void> setCurrency(
    String newCurrency, {
    String? userId,
    String? email,
    String? displayName,
  }) async {
    final normalized = CurrencyFormatter.normalize(newCurrency);
    if (_currency != normalized) {
      _currency = normalized;
      notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefKey, normalized);
    } catch (_) {}

    if (userId != null && userId.isNotEmpty) {
      try {
        await DatabaseService().updateCurrencyPreference(userId, normalized);
      } catch (e) {
        debugPrint('[CurrencyProvider] Supabase currency sync notice: $e');
      }
    }
  }

  Future<void> syncFromProfile(String? profileCurrency) async {
    final normalized = CurrencyFormatter.normalize(profileCurrency);
    if (_currency != normalized) {
      _currency = normalized;
      notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefKey, normalized);
    } catch (_) {}
  }

  void reset() {
    _currency = CurrencyFormatter.defaultCurrency;
    _loaded = false;
    notifyListeners();
  }
}
