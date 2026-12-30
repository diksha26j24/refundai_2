import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:refundia/models/app_user.dart';
import 'package:refundia/models/quiz_result_record.dart';
import 'package:refundia/services/local_store.dart';

QuizResultRecord _result({
  int score = 8,
  int total = 10,
  int answered = 10,
  int percentage = 80,
  DateTime? completedAt,
}) {
  return QuizResultRecord(
    score: score,
    total: total,
    answered: answered,
    percentage: percentage,
    completedAt: completedAt ?? DateTime.utc(2026, 12, 30, 10, 15),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalStore bookmarks', () {
    test('toggles, trims, deduplicates, and keeps newest bookmarks first', () async {
      expect(await LocalStore.getBookmarkedTopicIds(), isEmpty);
      expect(await LocalStore.isTopicBookmarked('otp-and-fee-requests'), isFalse);

      expect(await LocalStore.toggleBookmark(''), isFalse);
      expect(await LocalStore.toggleBookmark('   '), isFalse);
      expect(await LocalStore.getBookmarkedTopicIds(), isEmpty);

      expect(await LocalStore.toggleBookmark(' otp-and-fee-requests '), isTrue);
      expect(await LocalStore.isTopicBookmarked('otp-and-fee-requests'), isTrue);
      expect(await LocalStore.toggleBookmark('return-window-basics'), isTrue);
      expect(
        await LocalStore.getBookmarkedTopicIds(),
        ['return-window-basics', 'otp-and-fee-requests'],
      );

      expect(await LocalStore.toggleBookmark('otp-and-fee-requests'), isFalse);
      expect(await LocalStore.isTopicBookmarked('otp-and-fee-requests'), isFalse);
      expect(
        await LocalStore.getBookmarkedTopicIds(),
        ['return-window-basics'],
      );

      await LocalStore.removeBookmark('return-window-basics');
      await LocalStore.removeBookmark('missing-topic');
      await LocalStore.removeBookmark('   ');
      expect(await LocalStore.getBookmarkedTopicIds(), isEmpty);
    });

    test('persists raw JSON and ignores corrupt or duplicate stored entries', () async {
      await LocalStore.toggleBookmark('return-window-basics');
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('bookmarked_topics'),
        jsonEncode(['return-window-basics']),
      );

      SharedPreferences.setMockInitialValues({
        'bookmarked_topics': jsonEncode([
          ' otp-and-fee-requests ',
          'otp-and-fee-requests',
          42,
          '',
          null,
          'return-window-basics',
        ]),
      });
      expect(
        await LocalStore.getBookmarkedTopicIds(),
        ['otp-and-fee-requests', 'return-window-basics'],
      );

      SharedPreferences.setMockInitialValues({
        'bookmarked_topics': 'not-json',
      });
      expect(await LocalStore.getBookmarkedTopicIds(), isEmpty);

      SharedPreferences.setMockInitialValues({
        'bookmarked_topics': jsonEncode({'topic': 'return-window-basics'}),
      });
      expect(await LocalStore.getBookmarkedTopicIds(), isEmpty);
    });
  });

  group('LocalStore progress', () {
    test('toggles and marks completed topics idempotently', () async {
      expect(await LocalStore.getCompletedTopicIds(), isEmpty);
      expect(await LocalStore.isTopicCompleted('otp-and-fee-requests'), isFalse);

      expect(await LocalStore.toggleTopicCompleted(''), isFalse);
      expect(await LocalStore.toggleTopicCompleted('   '), isFalse);
      await LocalStore.markTopicCompleted('');
      expect(await LocalStore.getCompletedTopicIds(), isEmpty);

      expect(
        await LocalStore.toggleTopicCompleted('otp-and-fee-requests'),
        isTrue,
      );
      await LocalStore.markTopicCompleted('otp-and-fee-requests');
      expect(await LocalStore.toggleTopicCompleted('return-window-basics'), isTrue);
      await LocalStore.markTopicCompleted('return-window-basics');

      expect(
        await LocalStore.getCompletedTopicIds(),
        ['return-window-basics', 'otp-and-fee-requests'],
      );
      expect(await LocalStore.isTopicCompleted('return-window-basics'), isTrue);

      expect(
        await LocalStore.toggleTopicCompleted('otp-and-fee-requests'),
        isFalse,
      );
      expect(await LocalStore.isTopicCompleted('otp-and-fee-requests'), isFalse);
      expect(
        await LocalStore.getCompletedTopicIds(),
        ['return-window-basics'],
      );
    });

    test('keeps progress independent from bookmarks and filters corrupt entries', () async {
      await LocalStore.toggleBookmark('return-window-basics');
      expect(await LocalStore.getCompletedTopicIds(), isEmpty);

      await LocalStore.toggleTopicCompleted('otp-and-fee-requests');
      expect(
        await LocalStore.getBookmarkedTopicIds(),
        ['return-window-basics'],
      );
      expect(
        await LocalStore.getCompletedTopicIds(),
        ['otp-and-fee-requests'],
      );

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('completed_topics'),
        contains('otp-and-fee-requests'),
      );

      SharedPreferences.setMockInitialValues({
        'completed_topics': jsonEncode([
          ' return-window-basics ',
          'return-window-basics',
          false,
          null,
          'otp-and-fee-requests',
        ]),
      });
      expect(
        await LocalStore.getCompletedTopicIds(),
        ['return-window-basics', 'otp-and-fee-requests'],
      );

      SharedPreferences.setMockInitialValues({'completed_topics': '{bad-json'});
      expect(await LocalStore.getCompletedTopicIds(), isEmpty);
    });
  });

  group('LocalStore storage', () {
    test('normalizes valid sessions and clears invalid sessions', () async {
      expect(await LocalStore.getSessionEmail(), isNull);

      await LocalStore.saveSessionEmail('  ASHA@Example.COM  ');
      expect(await LocalStore.getSessionEmail(), 'asha@example.com');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('session_email'), 'asha@example.com');

      await LocalStore.saveSessionEmail('not-an-email');
      expect(await LocalStore.getSessionEmail(), isNull);
      expect(prefs.getString('session_email'), isNull);

      await LocalStore.saveSessionEmail('valid@example.com');
      await LocalStore.clearSession();
      expect(await LocalStore.getSessionEmail(), isNull);
    });

    test('registers valid accounts and rejects invalid or duplicate entries', () async {
      await LocalStore.registerUser(
        const AppUser(name: ' A ', email: 'valid@example.com', passwordHash: 'h'),
      );
      await LocalStore.registerUser(
        const AppUser(name: 'Bad Email', email: 'bad-email', passwordHash: 'h'),
      );
      expect(await LocalStore.getRegisteredUsers(), isEmpty);

      await LocalStore.registerUser(
        const AppUser(
          name: '  Asha Demo  ',
          email: ' ASHA@Example.COM ',
          passwordHash: 'hash-one',
        ),
      );
      await LocalStore.registerUser(
        const AppUser(
          name: 'Duplicate Asha',
          email: 'asha@example.com',
          passwordHash: 'hash-two',
        ),
      );

      final users = await LocalStore.getRegisteredUsers();
      expect(users, hasLength(1));
      expect(users.first.name, 'Asha Demo');
      expect(users.first.email, 'asha@example.com');
      expect(users.first.passwordHash, 'hash-one');
      expect(
        (await LocalStore.findUserByEmail('  ASHA@EXAMPLE.COM '))?.name,
        'Asha Demo',
      );
    });

    test('filters malformed stored accounts while keeping valid records', () async {
      SharedPreferences.setMockInitialValues({
        'demo_users': jsonEncode([
          {
            'name': ' Asha Demo ',
            'email': 'ASHA@Example.com',
            'passwordHash': 'hash-one',
          },
          {'name': '', 'email': 'missing@example.com', 'passwordHash': 'h'},
          {'name': 'Bad Email', 'email': 'bad-email', 'passwordHash': 'h'},
          {'name': 'Wrong Type', 'email': 7, 'passwordHash': 'h'},
          'bad-entry',
          {
            'name': 'Duplicate',
            'email': 'asha@example.com',
            'passwordHash': 'hash-two',
          },
        ]),
      });

      final users = await LocalStore.getRegisteredUsers();
      expect(users, hasLength(1));
      expect(users.first.name, 'Asha Demo');
      expect(users.first.email, 'asha@example.com');
      expect(users.first.passwordHash, 'hash-one');
    });

    test('updates profiles, syncs sessions, and rejects invalid or duplicate changes', () async {
      SharedPreferences.setMockInitialValues({
        'session_email': 'asha@example.com',
        'demo_users': jsonEncode([
          {
            'name': 'Asha Demo',
            'email': 'asha@example.com',
            'passwordHash': 'hash-one',
          },
          {
            'name': 'Ravi Demo',
            'email': 'ravi@example.com',
            'passwordHash': 'hash-two',
          },
        ]),
      });

      expect(
        await LocalStore.updateUserProfile(
          currentEmail: ' ASHA@Example.com ',
          name: '  Asha Updated  ',
          email: ' ASHA.NEW@Example.COM ',
        ),
        isTrue,
      );
      expect(await LocalStore.getSessionEmail(), 'asha.new@example.com');
      expect(await LocalStore.findUserByEmail('asha@example.com'), isNull);
      final updated = await LocalStore.findUserByEmail('asha.new@example.com');
      expect(updated, isNotNull);
      expect(updated!.name, 'Asha Updated');
      expect(updated.passwordHash, 'hash-one');

      expect(
        await LocalStore.updateUserProfile(
          currentEmail: 'asha.new@example.com',
          name: 'Asha Updated',
          email: 'ravi@example.com',
        ),
        isFalse,
      );
      expect(await LocalStore.getSessionEmail(), 'asha.new@example.com');
      expect(
        (await LocalStore.findUserByEmail('ravi@example.com'))?.name,
        'Ravi Demo',
      );

      expect(
        await LocalStore.updateUserProfile(
          currentEmail: 'asha.new@example.com',
          name: 'A',
          email: 'another@example.com',
        ),
        isFalse,
      );
      expect(
        await LocalStore.updateUserProfile(
          currentEmail: 'asha.new@example.com',
          name: 'Valid Name',
          email: 'bad-email',
        ),
        isFalse,
      );
    });

    test('persists preferences and falls back to defaults for invalid values', () async {
      expect(await LocalStore.getThemeModeName(), 'system');
      expect(await LocalStore.getTextSizeName(), 'standard');
      expect(await LocalStore.getConfirmLogout(), isFalse);

      await LocalStore.saveThemeModeName('dark');
      await LocalStore.saveTextSizeName('large');
      await LocalStore.saveConfirmLogout(true);

      expect(await LocalStore.getThemeModeName(), 'dark');
      expect(await LocalStore.getTextSizeName(), 'large');
      expect(await LocalStore.getConfirmLogout(), isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('theme_mode'), 'dark');
      expect(prefs.getString('text_size'), 'large');
      expect(prefs.getBool('confirm_logout'), isTrue);

      await LocalStore.saveThemeModeName('neon');
      await LocalStore.saveTextSizeName('giant');
      expect(await LocalStore.getThemeModeName(), 'system');
      expect(await LocalStore.getTextSizeName(), 'standard');

      SharedPreferences.setMockInitialValues({
        'theme_mode': 'dark',
        'text_size': 'large',
        'confirm_logout': true,
      });
      expect(await LocalStore.getThemeModeName(), 'dark');
      expect(await LocalStore.getTextSizeName(), 'large');
      expect(await LocalStore.getConfirmLogout(), isTrue);
    });

    test('saves valid quiz results newest first and ignores invalid results', () async {
      await LocalStore.saveQuizResult(
        _result(
          score: 8,
          percentage: 80,
          completedAt: DateTime.utc(2026, 12, 29, 10),
        ),
      );
      await LocalStore.saveQuizResult(
        _result(
          score: 10,
          percentage: 100,
          completedAt: DateTime.utc(2026, 12, 30, 11),
        ),
      );
      await LocalStore.saveQuizResult(
        _result(
          score: 11,
          percentage: 110,
          completedAt: DateTime.utc(2026, 12, 30, 12),
        ),
      );

      final history = await LocalStore.getQuizHistory();
      expect(history.map((result) => result.score).toList(), [10, 8]);
      final latest = await LocalStore.getLastQuizResult();
      expect(latest, isNotNull);
      expect(latest!.score, 10);
      expect(latest.percentage, 100);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('quiz_history'), contains('"percentage":100'));
      expect(prefs.getString('last_quiz_result'), contains('"score":10'));
    });

    test('falls back to the last quiz result when history is corrupt', () async {
      SharedPreferences.setMockInitialValues({
        'quiz_history': '{bad-json',
        'last_quiz_result': jsonEncode(_result(score: 7, percentage: 70)),
      });

      final history = await LocalStore.getQuizHistory();
      expect(history, hasLength(1));
      expect(history.first.score, 7);
      expect(history.first.percentage, 70);

      SharedPreferences.setMockInitialValues({
        'quiz_history': jsonEncode([
          {'score': 12, 'total': 10, 'answered': 10, 'percentage': 120},
          'bad-entry',
        ]),
        'last_quiz_result': jsonEncode(_result(score: 6, percentage: 60)),
      });
      final recovered = await LocalStore.getQuizHistory();
      expect(recovered, hasLength(1));
      expect(recovered.first.score, 6);
      expect(recovered.first.percentage, 60);
    });

    test('validates quiz result records and round-trips them through JSON', () {
      final record = _result(score: 9, total: 10, answered: 10, percentage: 90);
      expect(record.isValid, isTrue);
      expect(record.incorrect, 1);

      final restored = QuizResultRecord.fromJson(record.toJson());
      expect(restored.score, 9);
      expect(restored.total, 10);
      expect(restored.answered, 10);
      expect(restored.percentage, 90);
      expect(restored.completedAt, record.completedAt);
      expect(restored.isValid, isTrue);

      expect(
        _result(score: -1, percentage: 0).isValid,
        isFalse,
      );
      expect(
        _result(score: 11, percentage: 110).isValid,
        isFalse,
      );
      expect(
        _result(answered: 11).isValid,
        isFalse,
      );
      expect(
        _result(percentage: 101).isValid,
        isFalse,
      );
      expect(
        QuizResultRecord(
          score: 8,
          total: 10,
          answered: 10,
          percentage: 80,
          completedAt: DateTime.fromMillisecondsSinceEpoch(0),
        ).isValid,
        isFalse,
      );
      expect(_result(total: 0).isValid, isFalse);
    });

    test('parses malformed quiz result JSON into an invalid record', () {
      final parsed = QuizResultRecord.fromJson({
        'score': 'eight',
        'total': 'ten',
        'answered': null,
        'percentage': false,
        'completedAt': 123,
      });

      expect(parsed.score, -1);
      expect(parsed.total, 0);
      expect(parsed.answered, -1);
      expect(parsed.percentage, -1);
      expect(parsed.completedAt.millisecondsSinceEpoch, 0);
      expect(parsed.isValid, isFalse);
    });
  });
}
