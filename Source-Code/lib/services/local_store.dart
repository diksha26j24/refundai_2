import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

abstract final class LocalStore {
  static const String _sessionEmailKey = 'session_email';
  static const String _usersKey = 'demo_users';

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
    await prefs.setString(_sessionEmailKey, email.trim().toLowerCase());
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionEmailKey);
  }

  static Future<List<AppUser>> getRegisteredUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.trim().isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return [];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(AppUser.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<AppUser?> findUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    final users = await getRegisteredUsers();
    for (final user in users) {
      if (user.email.trim().toLowerCase() == normalized) {
        return user;
      }
    }
    return null;
  }

  static Future<void> registerUser(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getRegisteredUsers();
    users.add(
      AppUser(
        name: user.name.trim(),
        email: user.email.trim().toLowerCase(),
        passwordHash: user.passwordHash,
      ),
    );
    await prefs.setString(
      _usersKey,
      jsonEncode(users.map((item) => item.toJson()).toList()),
    );
  }
}
