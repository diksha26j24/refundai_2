import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/quiz_result_record.dart';

abstract final class LocalStore {
  static const String _sessionEmailKey = 'session_email';
  static const String _usersKey = 'demo_users';
  static const String _bookmarksKey = 'bookmarked_topics';
  static const String _lastQuizResultKey = 'last_quiz_result';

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

  static Future<List<String>> getBookmarkedTopicIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bookmarksKey);
    if (raw == null || raw.trim().isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return [];
      }
      final seen = <String>{};
      return decoded
          .whereType<String>()
          .map((id) => id.trim())
          .where((id) => id.isNotEmpty && seen.add(id))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveBookmarkedTopicIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bookmarksKey, jsonEncode(ids));
  }

  static Future<bool> isTopicBookmarked(String topicId) async {
    final ids = await getBookmarkedTopicIds();
    return ids.contains(topicId.trim());
  }

  static Future<bool> toggleBookmark(String topicId) async {
    final id = topicId.trim();
    if (id.isEmpty) {
      return false;
    }
    final ids = await getBookmarkedTopicIds();
    final wasBookmarked = ids.remove(id);
    if (!wasBookmarked) {
      ids.insert(0, id);
    }
    await _saveBookmarkedTopicIds(ids);
    return !wasBookmarked;
  }

  static Future<void> removeBookmark(String topicId) async {
    final id = topicId.trim();
    if (id.isEmpty) {
      return;
    }
    final ids = await getBookmarkedTopicIds();
    if (ids.remove(id)) {
      await _saveBookmarkedTopicIds(ids);
    }
  }

  static Future<void> saveQuizResult(QuizResultRecord result) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastQuizResultKey, jsonEncode(result.toJson()));
  }

  static Future<QuizResultRecord?> getLastQuizResult() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastQuizResultKey);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final result = QuizResultRecord.fromJson(decoded);
      return result.isValid ? result : null;
    } catch (_) {
      return null;
    }
  }
}
