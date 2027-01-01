import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _modeKey = 'finwise_theme_mode';
  ThemeMode _themeMode = ThemeMode.light;
  bool _loaded = false;
  bool _skipMaterialLerp = false;

  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _loaded;

  /// When true, [MaterialApp] swaps themes in a single frame underneath the
  /// GPU circular-reveal snapshot so the revealed area is immediately crisp.
  bool get skipMaterialLerp => _skipMaterialLerp;

  bool isDark(BuildContext context) {
    if (_themeMode == ThemeMode.dark) return true;
    if (_themeMode == ThemeMode.light) return false;
    return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  }

  /// Header Sun/Moon toggle: simple one-tap switch between Light and Dark
  /// based on the currently resolved theme.
  Future<void> toggleTheme(
    BuildContext context, {
    bool instantForReveal = false,
  }) async {
    final next = isDark(context) ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next, instantForReveal: instantForReveal);
  }

  void clearSkipMaterialLerp() {
    if (!_skipMaterialLerp) return;
    _skipMaterialLerp = false;
    notifyListeners();
  }

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_modeKey) ??
        preferences.getString('theme') ??
        preferences.getString('profile_theme_preference');
    _themeMode = _modeFromName(saved);
    _loaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(
    ThemeMode mode, {
    bool instantForReveal = false,
  }) async {
    _skipMaterialLerp = instantForReveal;
    _themeMode = mode;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    final name = _nameFromMode(_themeMode);
    await preferences.setString(_modeKey, name);
    await preferences.setString('theme', name);
    await preferences.setString('profile_theme_preference', name);
  }

  static ThemeMode _modeFromName(String? name) {
    switch (name) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      case 'light':
      default:
        // Default explicitly to light on first visit when no value is saved
        return ThemeMode.light;
    }
  }

  static String _nameFromMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
