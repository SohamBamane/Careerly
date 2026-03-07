import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static const String _themeKey = 'isDarkMode';
  static late SharedPreferences _prefs;

  // Initialize SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Get dark mode preference
  static bool isDarkMode() {
    return _prefs.getBool(_themeKey) ?? false;
  }

  // Set dark mode preference
  static Future<void> setDarkMode(bool isDark) async {
    await _prefs.setBool(_themeKey, isDark);
  }

  // Toggle dark mode
  static Future<void> toggleDarkMode() async {
    final currentMode = isDarkMode();
    await setDarkMode(!currentMode);
  }
}
