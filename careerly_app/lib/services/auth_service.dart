import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _tokenKey = "auth_token";
  static const String _userKey = "auth_user";
  static const String _lastActivityKey = "last_activity";
  static const int _sessionDays = 30; // Session expires after 30 days of inactivity

  /// ✅ Save token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await _updateLastActivity(); // Update activity when token is saved
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// ✅ Save user object (id, email, name etc.)
  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userKey);
    if (data != null) {
      return jsonDecode(data);
    }
    return null;
  }

  /// ✅ Track last activity time
  static Future<void> _updateLastActivity() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastActivityKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// ✅ Update activity (call this when user uses the app)
  static Future<void> updateActivity() async {
    await _updateLastActivity();
  }

  /// ✅ Check if session is still valid (active within last 30 days)
  static Future<bool> isSessionValid() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    
    if (token == null || token.isEmpty) {
      return false;
    }

    final lastActivity = prefs.getInt(_lastActivityKey);
    if (lastActivity == null) {
      return false;
    }

    final lastActivityDate = DateTime.fromMillisecondsSinceEpoch(lastActivity);
    final daysSinceActivity = DateTime.now().difference(lastActivityDate).inDays;

    // Session is valid if user was active within the last 30 days
    if (daysSinceActivity >= _sessionDays) {
      // Session expired due to inactivity - clear data
      await logout();
      return false;
    }

    return true;
  }

  /// ✅ Check if user is logged in and session is valid
  static Future<bool> isLoggedIn() async {
    return await isSessionValid();
  }

  /// ✅ Clear session
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_lastActivityKey);
  }
}
