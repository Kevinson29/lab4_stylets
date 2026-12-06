import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemePrefs {
  static const _storage = FlutterSecureStorage();
  static const _key = 'app_theme_mode'; // 'dark' or 'light'

  /// Loads the saved theme mode. Defaults to dark if not found.
  static Future<ThemeMode> loadThemeMode() async {
    final value = await _storage.read(key: _key);
    if (value == 'light') return ThemeMode.light;
    return ThemeMode.dark; // Default
  }

  /// Saves the user's preference securely.
  static Future<void> saveThemeMode(ThemeMode mode) async {
    final value = mode == ThemeMode.light ? 'light' : 'dark';
    await _storage.write(key: _key, value: value);
  }
}