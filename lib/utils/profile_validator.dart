/// Validates user profile and financial preference inputs for FinWise settings
/// forms with consistent inline error messages (AIO-184).
class ProfileValidator {
  static const List<String> supportedCurrencies = [
    'RM',
    'USD',
    'SGD',
    'EUR',
    'GBP',
  ];

  static const double maxMonthlyBudget = 10000000;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _usernameRegex = RegExp(r'^[A-Za-z0-9_]{3,30}$');
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9\s\-]{7,18}$');

  /// Validates display name (non-empty, `2..60` characters, no HTML brackets).
  static String? validateDisplayName(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Display name is required.';
    }
    if (trimmed.contains('<') || trimmed.contains('>')) {
      return 'Display name cannot contain < or > characters.';
    }
    if (trimmed.length < 2 || trimmed.length > 60) {
      return 'Display name must be between 2 and 60 characters.';
    }
    return null;
  }

  /// Validates email address format.
  static String? validateEmail(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Email address is required.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  /// Validates username (`3..30` letters, numbers, or underscores).
  static String? validateUsername(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Username is required.';
    }
    if (!_usernameRegex.hasMatch(trimmed)) {
      return 'Username must be 3-30 letters, numbers, or underscores.';
    }
    return null;
  }

  /// Validates optional phone number format when non-empty.
  static String? validatePhone(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return null;
    if (!_phoneRegex.hasMatch(trimmed)) {
      return 'Enter a valid phone number (7-18 digits).';
    }
    return null;
  }

  /// Validates supported currency selection (`RM`, `USD`, `SGD`, `EUR`, `GBP`).
  static String? validateCurrency(String? raw) {
    final trimmed = (raw ?? '').trim().toUpperCase();
    if (!supportedCurrencies.contains(trimmed)) {
      return 'Select a supported currency (RM, USD, SGD, EUR, GBP).';
    }
    return null;
  }

  /// Validates monthly budget limit (`> 0` and `<= 10,000,000`).
  static String? validateMonthlyBudget(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Monthly budget limit is required.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Monthly budget must be a valid number.';
    }
    if (parsed <= 0) {
      return 'Monthly budget must be greater than 0.';
    }
    if (parsed > maxMonthlyBudget) {
      return 'Monthly budget cannot exceed 10,000,000.';
    }
    return null;
  }

  /// Validates all profile fields at once and returns errors keyed by field name.
  static Map<String, String> validateAll({
    required String displayName,
    required String email,
    required String username,
    String? phone,
    required String currency,
    required String monthlyBudget,
  }) {
    final errors = <String, String>{};
    final checks = <String, String?>{
      'displayName': validateDisplayName(displayName),
      'email': validateEmail(email),
      'username': validateUsername(username),
      'phone': validatePhone(phone),
      'currency': validateCurrency(currency),
      'monthlyBudget': validateMonthlyBudget(monthlyBudget),
    };
    checks.forEach((field, error) {
      if (error != null) errors[field] = error;
    });
    return errors;
  }
}
