import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController(this._sharedPreferences)
    : _themeMode = _parseThemeMode(_sharedPreferences.getString(_themeModeKey));

  static const _themeModeKey = 'eco_equity_theme_mode';

  final SharedPreferences _sharedPreferences;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> toggleTheme() async {
    _themeMode = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await _sharedPreferences.setString(_themeModeKey, _themeMode.name);
    notifyListeners();
  }

  static ThemeMode _parseThemeMode(String? value) {
    return switch (value) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.dark,
    };
  }
}
