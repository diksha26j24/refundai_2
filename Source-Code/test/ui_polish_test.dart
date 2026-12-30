import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';
import 'package:refundia/models/app_user.dart';
import 'package:refundia/services/local_store.dart';
import 'package:refundia/utils/password_hash.dart';

const allCorrectAnswers = <String, int>{
  'return-window-basics': 2,
  'damaged-or-wrong-item': 0,
  'refund-delays': 2,
  'cancellation-charges': 0,
  'delayed-or-cancelled-trips': 3,
  'unexpected-auto-renewals': 2,
  'duplicate-or-wrong-charges': 1,
  'fake-refund-links': 3,
  'otp-and-fee-requests': 1,
  'safe-complaint-habits': 3,
};

void configureSmallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 640);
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

void expectNoLayoutException(WidgetTester tester, String screen) {
  final exception = tester.takeException();
  expect(exception, isNull, reason: '$screen threw $exception');
}

Future<void> scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    240,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Small dark screen with large text renders all tabs and detail screens without overflow', (tester) async {
    configureSmallView(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({
      'session_email': 'asha@example.com',
      'demo_users': jsonEncode([
        {
          'name': 'Asha Demo',
          'email': 'asha@example.com',
          'passwordHash': hashDemoPassword('secret123'),
        },
      ]),
      'bookmarked_topics': jsonEncode(['return-window-basics']),
      'completed_topics': jsonEncode(['return-window-basics']),
      'theme_mode': 'dark',
      'text_size': 'large',
      'confirm_logout': true,
      'quiz_history': jsonEncode([
        {
          'score': 9,
          'total': 10,
          'answered': 10,
          'percentage': 90,
          'completedAt': '2026-12-30T10:15:00.000Z',
        },
      ]),
    });
    await startApp(tester);
    expectNoLayoutException(tester, 'Dashboard');

    await tester.tap(find.text('Learn'));
    await waitForLocalContent(tester);
    expectNoLayoutException(tester, 'Learn');
    await tester.enterText(
      find.byKey(const ValueKey('learn-search-field')),
      'refund',
    );
    await tester.pumpAndSettle();
    expectNoLayoutException(tester, 'Learn search results');
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await waitForLocalContent(tester);
    expectNoLayoutException(tester, 'Saved');

    await tester.tap(find.text('Quiz'));
    await waitForLocalContent(tester);
    expectNoLayoutException(tester, 'Quiz start');
    final startButton = find.byKey(const ValueKey('quiz-start-button'));
    await scrollTo(tester, startButton);
    await tester.tap(startButton);
    await tester.pumpAndSettle();
    expectNoLayoutException(tester, 'Quiz question');
    final lastQuestionNav = find.byKey(const ValueKey('quiz-nav-10'));
    await scrollTo(tester, lastQuestionNav);
    await tester.tap(lastQuestionNav);
    await tester.pumpAndSettle();
    expectNoLayoutException(tester, 'Quiz last question');

    await tester.tap(find.text('Profile'));
    await waitForLocalContent(tester);
    expectNoLayoutException(tester, 'Profile');
    final themeSelector = find.byKey(const ValueKey('theme-mode-selector'));
    await scrollTo(tester, themeSelector);
    expectNoLayoutException(tester, 'Profile theme settings');
    final textSizeSelector = find.byKey(const ValueKey('text-size-selector'));
    await scrollTo(tester, textSizeSelector);
    expectNoLayoutException(tester, 'Profile text size settings');
    final logoutButton = find.widgetWithText(FilledButton, 'Logout');
    await scrollTo(tester, logoutButton);
    expectNoLayoutException(tester, 'Profile bottom');

    final editButton = find.byKey(const ValueKey('edit-profile-button'));
    await scrollTo(tester, editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();
    expectNoLayoutException(tester, 'Edit profile');
    await tester.pageBack();
    await tester.pumpAndSettle();

    final infoButton = find.byKey(const ValueKey('app-info-button'));
    await scrollTo(tester, infoButton);
    await tester.tap(infoButton);
    await tester.pumpAndSettle();
    expectNoLayoutException(tester, 'Application information');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    final quickReference = find.byKey(const ValueKey('dashboard-quick-reference'));
    await scrollTo(tester, quickReference);
    await tester.tap(quickReference);
    await waitForLocalContent(tester);
    expectNoLayoutException(tester, 'Quick reference');
    final firstCard = find.byKey(const ValueKey('reference-card-keep-proof'));
    await scrollTo(tester, firstCard);
    await tester.tap(firstCard);
    await waitForLocalContent(tester);
    expectNoLayoutException(tester, 'Quick reference detail');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    final firstFeature = find.text('Refund Basics');
    await scrollTo(tester, firstFeature);
    await tester.tap(firstFeature);
    await tester.pumpAndSettle();
    expectNoLayoutException(tester, 'Feature detail');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await waitForLocalContent(tester);
    final topic = find.byKey(const ValueKey('topic-return-window-basics'));
    await scrollTo(tester, topic);
    await tester.tap(topic);
    await tester.pumpAndSettle();
    expectNoLayoutException(tester, 'Topic detail');
    await scrollTo(tester, find.byKey(const ValueKey('topic-complete-toggle')));
    await scrollTo(tester, find.text('Back to categories'));
    expectNoLayoutException(tester, 'Topic detail bottom');
  });

  testWidgets('Quiz result screen fits small dark screen with large text', (tester) async {
    configureSmallView(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({
      'session_email': 'demo@refundia.local',
      'theme_mode': 'dark',
      'text_size': 'large',
    });
    await startApp(tester);
    await tester.tap(find.text('Quiz'));
    await waitForLocalContent(tester);
    final startButton = find.byKey(const ValueKey('quiz-start-button'));
    await scrollTo(tester, startButton);
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    var questionNumber = 1;
    for (final entry in allCorrectAnswers.entries) {
      final option = find.byKey(
        ValueKey('quiz-option-${entry.key}-${entry.value}'),
      );
      await scrollTo(tester, option);
      await tester.tap(option);
      await tester.pumpAndSettle();
      if (questionNumber < 10) {
        final nextButton = find.byKey(const ValueKey('quiz-next-button'));
        await scrollTo(tester, nextButton);
        await tester.tap(nextButton);
        await tester.pumpAndSettle();
        questionNumber++;
      }
    }

    final finishButton = find.byKey(const ValueKey('quiz-next-button'));
    await scrollTo(tester, finishButton);
    await tester.tap(finishButton);
    await tester.pumpAndSettle();
    expect(find.text('Quiz complete!'), findsOneWidget);
    expectNoLayoutException(tester, 'Quiz result');
    await scrollTo(tester, find.byKey(const ValueKey('quiz-retry-button')));
    expectNoLayoutException(tester, 'Quiz result bottom');
  });

  testWidgets('Auth forms render at small size with large text and validate input', (tester) async {
    configureSmallView(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({
      'theme_mode': 'dark',
      'text_size': 'large',
    });
    await startApp(tester);
    expect(find.text('Welcome back'), findsOneWidget);
    expectNoLayoutException(tester, 'Login');

    final createAccount = find.widgetWithText(
      OutlinedButton,
      'Create an account',
    );
    await scrollTo(tester, createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();
    expect(find.text('Join Refundia'), findsOneWidget);
    expectNoLayoutException(tester, 'Register');

    final fields = find.byType(TextFormField);
    final createButton = find.widgetWithText(FilledButton, 'Create Account');
    await scrollTo(tester, createButton);
    await tester.tap(createButton);
    await tester.pump();
    expect(find.text('Name is required.'), findsOneWidget);
    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    await tester.enterText(fields.at(0), 'A');
    await tester.enterText(fields.at(1), 'bad-email');
    await tester.enterText(fields.at(2), '123');
    await scrollTo(tester, createButton);
    await tester.tap(createButton);
    await tester.pump();
    expect(find.text('Name must be at least 2 characters.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters.'), findsOneWidget);
    expectNoLayoutException(tester, 'Register validation');

    final backToLogin = find.widgetWithText(OutlinedButton, 'Back to Login');
    await scrollTo(tester, backToLogin);
    await tester.tap(backToLogin);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Local store remains usable without network and persisted data loads offline', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStore.saveSessionEmail('offline@example.com');
    await LocalStore.registerUser(
      const AppUser(
        name: 'Offline User',
        email: 'offline@example.com',
        passwordHash: 'hash',
      ),
    );
    expect(await LocalStore.getSessionEmail(), 'offline@example.com');
    expect((await LocalStore.findUserByEmail('offline@example.com'))?.name, 'Offline User');
  });
}
