import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages active ThemeMode (System, Dark, Light) and persists to SharedPreferences.
class ThemeCubit extends Cubit<ThemeMode> {
  final SharedPreferences sharedPreferences;
  static const String _themePreferenceKey = 'app_theme_mode';

  ThemeCubit({required this.sharedPreferences})
    : super(_getInitialTheme(sharedPreferences));

  static ThemeMode _getInitialTheme(SharedPreferences prefs) {
    final savedTheme = prefs.getString(_themePreferenceKey);
    if (savedTheme == 'light') return ThemeMode.light;
    if (savedTheme == 'dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  void setThemeMode(ThemeMode mode) async {
    emit(mode);
    switch (mode) {
      case ThemeMode.light:
        await sharedPreferences.setString(_themePreferenceKey, 'light');
        break;
      case ThemeMode.dark:
        await sharedPreferences.setString(_themePreferenceKey, 'dark');
        break;
      case ThemeMode.system:
        await sharedPreferences.setString(_themePreferenceKey, 'system');
        break;
    }
  }

  bool get isDarkMode {
    return state == ThemeMode.dark;
  }
}
