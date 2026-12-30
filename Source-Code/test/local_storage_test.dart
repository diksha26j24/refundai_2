import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';
import 'package:refundia/models/app_user.dart';
import 'package:refundia/models/quiz_result_record.dart';
import 'package:refundia/services/local_store.dart';
import 'package:refundia/utils/password_hash.dart';

void configureTestView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> waitForLocalContent(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

Future<void> startApp(WidgetTester tester) async {
  await tester.pumpWidget(const RefundiaApp());
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
}

Future<void> openProfileTab(WidgetTester tester) async {
  await tester.tap(find.text('Profile'));
  await waitForLocalContent(tester);
}

Future<void> openSavedTab(WidgetTester tester) async {
  await tester.tap(find.text('Saved'));
  await waitForLocalContent(tester);
}

Future<void> scrollProfileTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LocalStore returns safe defaults for missing, invalid, or mistyped data', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await LocalStore.getSessionEmail(), isNull);
    expect(await LocalStore.getRegisteredUsers(), isEmpty);
    expect(await LocalStore.findUserByEmail('missing@example.com'), isNull);
    expect(await LocalStore.getBookmarkedTopicIds(), isEmpty);
    expect(await LocalStore.getCompletedTopicIds(), isEmpty);
    expect(await LocalStore.getLastQuizResult(), isNull);
    expect(await LocalStore.getQuizHistory(), isEmpty);
    expect(await LocalStore.getThemeModeName(), 'system');
    expect(await LocalStore.getTextSizeName(), 'standard');
    expect(await LocalStore.getConfirmLogout(), isFalse);

    SharedPreferences.setMockInitialValues({
      'session_email': '   ',
      'demo_users': 'not-json',
      'bookmarked_topics': '{bad-json',
      'completed_topics': '{"not":"a-list"}',
      'last_quiz_result': 'not-json',
      'quiz_history': 'not-json',
      'theme_mode': 'neon',
      'text_size': 'giant',
      'confirm_logout': 'yes',
    });

    expect(await LocalStore.getSessionEmail(), isNull);
    expect(await LocalStore.getRegisteredUsers(), isEmpty);
    expect(await LocalStore.getBookmarkedTopicIds(), isEmpty);
    expect(await LocalStore.getCompletedTopicIds(), isEmpty);
    expect(await LocalStore.getLastQuizResult(), isNull);
    expect(await LocalStore.getQuizHistory(), isEmpty);
    expect(await LocalStore.getThemeModeName(), 'system');
    expect(await LocalStore.getTextSizeName(), 'standard');
    expect(await LocalStore.getConfirmLogout(), isFalse);

    SharedPreferences.setMockInitialValues({'session_email': 'not-an-email'});
    expect(await LocalStore.getSessionEmail(), isNull);
    await LocalStore.saveSessionEmail('also-not-an-email');
    expect(await LocalStore.getSessionEmail(), isNull);

    SharedPreferences.setMockInitialValues({
      'session_email': 123,
      'demo_users': ['not', 'a', 'string'],
      'bookmarked_topics': 42,
      'completed_topics': true,
      'last_quiz_result': 99,
      'quiz_history': 99,
      'theme_mode': 7,
      'text_size': 7,
      'confirm_logout': 123,
    });

    expect(await LocalStore.getSessionEmail(), isNull);
    expect(await LocalStore.getRegisteredUsers(), isEmpty);
    expect(await LocalStore.getBookmarkedTopicIds(), isEmpty);
    expect(await LocalStore.getCompletedTopicIds(), isEmpty);
    expect(await LocalStore.getLastQuizResult(), isNull);
    expect(await LocalStore.getQuizHistory(), isEmpty);
    expect(await LocalStore.getThemeModeName(), 'system');
    expect(await LocalStore.getTextSizeName(), 'standard');
    expect(await LocalStore.getConfirmLogout(), isFalse);
  });

  test('LocalStore skips corrupt entries while keeping valid stored data', () async {
    final passwordHash = hashDemoPassword('secret123');
    SharedPreferences.setMockInitialValues({
      'demo_users': jsonEncode([
        {
          'name': 'Asha Demo',
          'email': 'ASHA@Example.com',
          'passwordHash': passwordHash,
        },
        {'name': '', 'email': 'missing-name@example.com', 'passwordHash': 'x'},
        {'name': 'Bad Email', 'email': 'not-an-email', 'passwordHash': 'x'},
        {'name': 'Wrong Type', 'email': 123, 'passwordHash': 'x'},
        'bad-entry',
        {
          'name': 'Asha Duplicate',
          'email': 'asha@example.com',
          'passwordHash': 'other',
        },
      ]),
      'bookmarked_topics': jsonEncode([
        'return-window-basics',
        12,
        '   ',
        ' return-window-basics ',
        'otp-and-fee-requests',
        null,
      ]),
      'completed_topics': jsonEncode([
        'otp-and-fee-requests',
        'otp-and-fee-requests',
        false,
      ]),
      'quiz_history': jsonEncode([
        {
          'score': 8,
          'total': 10,
          'answered': 10,
          'percentage': 80,
          'completedAt': '2026-12-30T10:15:00.000Z',
        },
        {
          'score': 12,
          'total': 10,
          'answered': 10,
          'percentage': 120,
          'completedAt': '2026-12-30T10:15:00.000Z',
        },
        {
          'score': 'bad',
          'total': 10,
          'answered': 10,
          'percentage': 50,
          'completedAt': '2026-12-30T10:15:00.000Z',
        },
        {'score': 5, 'total': 10, 'answered': 10, 'percentage': 50},
        'bad-entry',
      ]),
      'last_quiz_result': jsonEncode({
        'score': 'bad',
        'total': 10,
        'answered': 10,
        'percentage': 50,
        'completedAt': '2026-12-30T10:15:00.000Z',
      }),
    });

    final users = await LocalStore.getRegisteredUsers();
    expect(users.length, 1);
    expect(users.first.name, 'Asha Demo');
    expect(users.first.email, 'asha@example.com');
    expect(users.first.passwordHash, passwordHash);
    expect(
      (await LocalStore.findUserByEmail('ASHA@EXAMPLE.COM'))!.name,
      'Asha Demo',
    );
    expect(
      await LocalStore.getBookmarkedTopicIds(),
      ['return-window-basics', 'otp-and-fee-requests'],
    );
    expect(
      await LocalStore.getCompletedTopicIds(),
      ['otp-and-fee-requests'],
    );
    final history = await LocalStore.getQuizHistory();
    expect(history.length, 1);
    expect(history.first.score, 8);
    expect(history.first.percentage, 80);
    expect(await LocalStore.getLastQuizResult(), isNull);

    SharedPreferences.setMockInitialValues({
      'last_quiz_result': jsonEncode({
        'score': 7,
        'total': 10,
        'answered': 10,
        'percentage': 70,
        'completedAt': '2026-12-30T10:15:00.000Z',
      }),
      'quiz_history': '{bad-json',
    });
    final recovered = await LocalStore.getQuizHistory();
    expect(recovered.length, 1);
    expect(recovered.first.score, 7);
    expect(recovered.first.percentage, 70);
  });

  test('LocalStore persists all local data types and ignores invalid saves', () async {
    SharedPreferences.setMockInitialValues({});
    final passwordHash = hashDemoPassword('secret123');
    await LocalStore.registerUser(
      AppUser(
        name: 'Asha Demo',
        email: 'ASHA@Example.com',
        passwordHash: passwordHash,
      ),
    );
    await LocalStore.saveSessionEmail('ASHA@Example.com');
    expect(await LocalStore.getSessionEmail(), 'asha@example.com');

    expect(await LocalStore.toggleBookmark('return-window-basics'), isTrue);
    expect(await LocalStore.toggleTopicCompleted('otp-and-fee-requests'), isTrue);

    final first = QuizResultRecord(
      score: 8,
      total: 10,
      answered: 10,
      percentage: 80,
      completedAt: DateTime.utc(2026, 12, 29, 10),
    );
    final second = QuizResultRecord(
      score: 10,
      total: 10,
      answered: 10,
      percentage: 100,
      completedAt: DateTime.utc(2026, 12, 30, 11),
    );
    await LocalStore.saveQuizResult(first);
    await LocalStore.saveQuizResult(second);
    await LocalStore.saveQuizResult(
      QuizResultRecord(
        score: 11,
        total: 10,
        answered: 10,
        percentage: 110,
        completedAt: DateTime.utc(2026, 12, 30, 12),
      ),
    );

    expect(
      await LocalStore.updateUserProfile(
        currentEmail: 'asha@example.com',
        name: 'Asha Updated',
        email: 'asha.new@example.com',
      ),
      isTrue,
    );
    await LocalStore.registerUser(
      AppUser(
        name: 'Duplicate User',
        email: 'asha.new@example.com',
        passwordHash: 'other',
      ),
    );
    await LocalStore.saveThemeModeName('dark');
    await LocalStore.saveTextSizeName('large');
    await LocalStore.saveConfirmLogout(true);

    final users = await LocalStore.getRegisteredUsers();
    expect(users.length, 1);
    expect(users.first.name, 'Asha Updated');
    expect(users.first.email, 'asha.new@example.com');
    expect(users.first.passwordHash, passwordHash);
    expect(await LocalStore.getSessionEmail(), 'asha.new@example.com');
    expect(await LocalStore.findUserByEmail('asha@example.com'), isNull);
    expect(await LocalStore.getBookmarkedTopicIds(), ['return-window-basics']);
    expect(await LocalStore.getCompletedTopicIds(), ['otp-and-fee-requests']);

    final history = await LocalStore.getQuizHistory();
    expect(history.map((result) => result.score).toList(), [10, 8]);
    final latest = await LocalStore.getLastQuizResult();
    expect(latest, isNotNull);
    expect(latest!.score, 10);
    expect(await LocalStore.getThemeModeName(), 'dark');
    expect(await LocalStore.getTextSizeName(), 'large');
    expect(await LocalStore.getConfirmLogout(), isTrue);

    await LocalStore.saveThemeModeName('neon');
    await LocalStore.saveTextSizeName('giant');
    expect(await LocalStore.getThemeModeName(), 'system');
    expect(await LocalStore.getTextSizeName(), 'standard');
  });

  testWidgets('Accounts, sessions, bookmarks, progress, quiz results, profiles, and preferences survive restart', (tester) async {
    configureTestView(tester);
    SharedPreferences.setMockInitialValues({});
    await LocalStore.registerUser(
      AppUser(
        name: 'Asha Demo',
        email: 'asha@example.com',
        passwordHash: hashDemoPassword('secret123'),
      ),
    );
    await LocalStore.saveSessionEmail('asha@example.com');
    await LocalStore.toggleBookmark('return-window-basics');
    await LocalStore.toggleTopicCompleted('otp-and-fee-requests');
    await LocalStore.saveQuizResult(
      QuizResultRecord(
        score: 8,
        total: 10,
        answered: 10,
        percentage: 80,
        completedAt: DateTime.utc(2026, 12, 30, 10, 15),
      ),
    );
    expect(
      await LocalStore.updateUserProfile(
        currentEmail: 'asha@example.com',
        name: 'Asha Stored',
        email: 'asha.stored@example.com',
      ),
      isTrue,
    );
    await LocalStore.saveThemeModeName('dark');
    await LocalStore.saveTextSizeName('large');
    await LocalStore.saveConfirmLogout(true);

    await startApp(tester);
    expect(find.text('Welcome back, Asha'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await startApp(tester);
    expect(find.text('Welcome back, Asha'), findsOneWidget);

    await openSavedTab(tester);
    expect(
      find.byKey(const ValueKey('saved-topic-return-window-basics')),
      findsOneWidget,
    );

    await openProfileTab(tester);
    expect(find.text('Asha Stored'), findsOneWidget);
    expect(find.text('asha.stored@example.com'), findsOneWidget);

    await scrollProfileTo(
      tester,
      find.byKey(const ValueKey('quiz-history')),
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('completed-topics-text'))).data,
      '1 of 10',
    );
    expect(
      find.byKey(const ValueKey('completed-topic-otp-and-fee-requests')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('quiz-history-percentage-0')))
          .data,
      '80%',
    );
    final latestStat = find.byKey(const ValueKey('quiz-history-latest'));
    expect(
      find.descendant(of: latestStat, matching: find.text('8/10')),
      findsOneWidget,
    );

    final themeSelector = find.byKey(const ValueKey('theme-mode-selector'));
    await scrollProfileTo(tester, themeSelector);
    expect(Theme.of(tester.element(themeSelector)).brightness, Brightness.dark);
    final textSizeSelector = find.byKey(const ValueKey('text-size-selector'));
    await scrollProfileTo(tester, textSizeSelector);
    expect(
      MediaQuery.textScalerOf(tester.element(textSizeSelector)).scale(10),
      closeTo(11.5, 0.01),
    );
    final confirmSwitch = find.byKey(const ValueKey('confirm-logout-switch'));
    await scrollProfileTo(tester, confirmSwitch);
    expect(tester.widget<SwitchListTile>(confirmSwitch).value, isTrue);

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-logout-button')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'asha.stored@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Asha'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('session_email'),
      'asha.stored@example.com',
    );
  });
}
