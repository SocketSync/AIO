import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  bool _loaded = false;

  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _loaded;

  bool isDark(BuildContext context) {
    if (_themeMode == ThemeMode.dark) return true;
    return false;
  }

  Future<void> toggleTheme(BuildContext context) async {
    final next = isDark(context) ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString('theme') ??
        preferences.getString('profile_theme_preference');
    _themeMode = _modeFromName(saved);
    _loaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    final name = _nameFromMode(_themeMode);
    await preferences.setString('theme', name);
    await preferences.setString('profile_theme_preference', name);
  }

  static ThemeMode _modeFromName(String? name) {
    if (name == 'dark') return ThemeMode.dark;
    // Default to light when no preference is saved (ignore OS prefers-color-scheme)
    return ThemeMode.light;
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
