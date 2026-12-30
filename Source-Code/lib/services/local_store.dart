import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/quiz_result_record.dart';

abstract final class LocalStore {
  static const String _sessionEmailKey = 'session_email';
  static const String _usersKey = 'demo_users';
  static const String _bookmarksKey = 'bookmarked_topics';
  static const String _completedTopicsKey = 'completed_topics';
  static const String _lastQuizResultKey = 'last_quiz_result';
  static const String _quizHistoryKey = 'quiz_history';
  static const String _themeModeKey = 'theme_mode';
  static const String _textSizeKey = 'text_size';
  static const String _confirmLogoutKey = 'confirm_logout';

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

  static Future<String> getThemeModeName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeModeKey) ?? 'system';
  }

  static Future<void> saveThemeModeName(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, value);
  }

  static Future<String> getTextSizeName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_textSizeKey) ?? 'standard';
  }

  static Future<void> saveTextSizeName(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_textSizeKey, value);
  }

  static Future<bool> getConfirmLogout() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_confirmLogoutKey) ?? false;
  }

  static Future<void> saveConfirmLogout(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_confirmLogoutKey, value);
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

  static Future<bool> updateUserProfile({
    required String currentEmail,
    required String name,
    required String email,
  }) async {
    final normalizedCurrent = currentEmail.trim().toLowerCase();
    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    if (trimmedName.length < 2 || normalizedEmail.isEmpty) {
      return false;
    }

    final users = await getRegisteredUsers();
    final targetIndex = users.indexWhere(
      (user) => user.email.trim().toLowerCase() == normalizedCurrent,
    );
    for (var index = 0; index < users.length; index++) {
      if (index == targetIndex) {
        continue;
      }
      if (users[index].email.trim().toLowerCase() == normalizedEmail) {
        return false;
      }
    }

    final existing = targetIndex >= 0 ? users[targetIndex] : null;
    final updated = AppUser(
      name: trimmedName,
      email: normalizedEmail,
      passwordHash: existing?.passwordHash ?? '',
    );
    if (targetIndex >= 0) {
      users[targetIndex] = updated;
    } else {
      users.add(updated);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _usersKey,
      jsonEncode(users.map((item) => item.toJson()).toList()),
    );
    await saveSessionEmail(normalizedEmail);
    return true;
  }

  static Future<List<String>> _getStoredTopicIds(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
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

  static Future<void> _saveStoredTopicIds(String key, List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(ids));
  }

  static Future<List<String>> getBookmarkedTopicIds() {
    return _getStoredTopicIds(_bookmarksKey);
  }

  static Future<void> _saveBookmarkedTopicIds(List<String> ids) {
    return _saveStoredTopicIds(_bookmarksKey, ids);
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

  static Future<List<String>> getCompletedTopicIds() {
    return _getStoredTopicIds(_completedTopicsKey);
  }

  static Future<void> _saveCompletedTopicIds(List<String> ids) {
    return _saveStoredTopicIds(_completedTopicsKey, ids);
  }

  static Future<bool> isTopicCompleted(String topicId) async {
    final ids = await getCompletedTopicIds();
    return ids.contains(topicId.trim());
  }

  static Future<void> markTopicCompleted(String topicId) async {
    final id = topicId.trim();
    if (id.isEmpty) {
      return;
    }
    final ids = await getCompletedTopicIds();
    if (ids.contains(id)) {
      return;
    }
    ids.insert(0, id);
    await _saveCompletedTopicIds(ids);
  }

  static Future<bool> toggleTopicCompleted(String topicId) async {
    final id = topicId.trim();
    if (id.isEmpty) {
      return false;
    }
    final ids = await getCompletedTopicIds();
    final wasCompleted = ids.remove(id);
    if (!wasCompleted) {
      ids.insert(0, id);
    }
    await _saveCompletedTopicIds(ids);
    return !wasCompleted;
  }

  static Future<void> saveQuizResult(QuizResultRecord result) async {
    final history = await getQuizHistory();
    history.insert(0, result);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastQuizResultKey, jsonEncode(result.toJson()));
    await prefs.setString(
      _quizHistoryKey,
      jsonEncode(history.map((item) => item.toJson()).toList()),
    );
  }

  static Future<List<QuizResultRecord>> getQuizHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_quizHistoryKey);
    if (raw == null || raw.trim().isEmpty) {
      final last = await getLastQuizResult();
      return last == null ? [] : [last];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return [];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(QuizResultRecord.fromJson)
          .where((result) => result.isValid)
          .toList();
    } catch (_) {
      return [];
    }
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
