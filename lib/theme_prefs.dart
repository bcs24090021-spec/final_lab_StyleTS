import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores the visual preference with Android Keystore-backed encryption.
class ThemePrefs {
  static const _key = 'app_theme_mode';
  // Android uses Keystore-backed encryption by default.
  static const _storage = FlutterSecureStorage();

  static Future<bool> loadThemeMode() async => (await _storage.read(key: _key)) != 'light';
  static Future<void> saveThemeMode(bool isDark) =>
      _storage.write(key: _key, value: isDark ? 'dark' : 'light');
}
