import 'package:shared_preferences/shared_preferences.dart';

abstract final class LocalStore {
  static const String _sessionEmailKey = 'session_email';

  static Future<String?> getSessionEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_sessionEmailKey);
    if (email == null || email.trim().isEmpty) {
      return null;
    }
    return email;
  }

  static Future<void> saveSessionEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionEmailKey, email);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionEmailKey);
  }
}
