import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';
import 'package:refundia/models/quiz_result_record.dart';
import 'package:refundia/services/local_store.dart';
import 'package:refundia/widgets/app_button.dart';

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

Future<void> openLearnTab(WidgetTester tester) async {
  await tester.tap(find.text('Learn'));
  await waitForLocalContent(tester);
}

Future<void> openProfileTab(WidgetTester tester) async {
  await tester.tap(find.text('Profile'));
  await waitForLocalContent(tester);
}

Future<void> dismissSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> backToCategories(WidgetTester tester) async {
  final backButton = find.widgetWithText(OutlinedButton, 'Back to categories');
  await tester.ensureVisible(backButton);
  await tester.pumpAndSettle();
  await tester.tap(backButton);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LocalStore tracks completed topics and toggles persistently', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await LocalStore.getCompletedTopicIds(), isEmpty);
    expect(await LocalStore.isTopicCompleted('otp-and-fee-requests'), isFalse);

    expect(
      await LocalStore.toggleTopicCompleted('otp-and-fee-requests'),
      isTrue,
    );
    expect(
      await LocalStore.toggleTopicCompleted('return-window-basics'),
      isTrue,
    );
    await LocalStore.markTopicCompleted('otp-and-fee-requests');
    await LocalStore.markTopicCompleted('   ');

    expect(await LocalStore.getCompletedTopicIds(), [
      'return-window-basics',
      'otp-and-fee-requests',
    ]);
    expect(await LocalStore.isTopicCompleted('otp-and-fee-requests'), isTrue);
    expect(
      (await SharedPreferences.getInstance()).getString('completed_topics'),
      contains('otp-and-fee-requests'),
    );

    expect(
      await LocalStore.toggleTopicCompleted('otp-and-fee-requests'),
      isFalse,
    );
    expect(await LocalStore.isTopicCompleted('otp-and-fee-requests'), isFalse);
    expect(await LocalStore.getCompletedTopicIds(), ['return-window-basics']);
    expect(await LocalStore.toggleTopicCompleted('  '), isFalse);
  });

  test(
    'LocalStore saves quiz history newest-first and keeps the latest result',
    () async {
      SharedPreferences.setMockInitialValues({});
      expect(await LocalStore.getQuizHistory(), isEmpty);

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

      final history = await LocalStore.getQuizHistory();
      expect(history.length, 2);
      expect(history[0].score, 10);
      expect(history[0].percentage, 100);
      expect(history[0].completedAt, second.completedAt);
      expect(history[1].score, 8);
      expect(history[1].percentage, 80);

      final latest = await LocalStore.getLastQuizResult();
      expect(latest, isNotNull);
      expect(latest!.score, 10);
      expect(latest.percentage, 100);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('quiz_history'), contains('"percentage":100'));
    },
  );

  test('Quiz history migrates the previous saved result and ignores invalid entries', () async {
    SharedPreferences.setMockInitialValues({
      'last_quiz_result': '{"score":8,"total":10,"answered":10,"percentage":80,"completedAt":"2026-12-30T10:15:00.000Z"}',
    });
    var history = await LocalStore.getQuizHistory();
    expect(history.length, 1);
    expect(history.first.score, 8);

    final next = QuizResultRecord(
      score: 9,
      total: 10,
      answered: 10,
      percentage: 90,
      completedAt: DateTime.utc(2026, 12, 31, 9),
    );
    await LocalStore.saveQuizResult(next);
    history = await LocalStore.getQuizHistory();
    expect(history.map((result) => result.score).toList(), [9, 8]);

    SharedPreferences.setMockInitialValues({'quiz_history': 'not-json'});
    expect(await LocalStore.getQuizHistory(), isEmpty);

    SharedPreferences.setMockInitialValues({
      'quiz_history': jsonEncode([
        {
          'score': 7,
          'total': 10,
          'answered': 10,
          'percentage': 70,
          'completedAt': '2026-12-30T10:15:00.000Z',
        },
        {
          'score': 12,
          'total': 10,
          'answered': 10,
          'percentage': 120,
          'completedAt': '2026-12-30T10:15:00.000Z',
        },
        'bad-entry',
      ]),
    });
    history = await LocalStore.getQuizHistory();
    expect(history.length, 1);
    expect(history.first.score, 7);
  });

  testWidgets(
    'Topic completion updates Profile progress and persists after restart',
    (tester) async {
      configureTestView(tester);
      SharedPreferences.setMockInitialValues({
        'session_email': 'demo@refundia.local',
      });
      await startApp(tester);

      await openLearnTab(tester);
      await tester.tap(
        find.byKey(const ValueKey('topic-return-window-basics')),
      );
      await tester.pumpAndSettle();

      final completeToggle = find.byKey(
        const ValueKey('topic-complete-toggle'),
      );
      await tester.ensureVisible(completeToggle);
      await tester.pumpAndSettle();
      expect(find.text('Mark as complete'), findsOneWidget);
      expect(find.byKey(const ValueKey('topic-completed-chip')), findsNothing);

      await tester.tap(completeToggle);
      await tester.pumpAndSettle();

      expect(find.text('Topic marked complete'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('topic-completed-chip')),
        findsOneWidget,
      );
      expect(tester.widget<AppButton>(completeToggle).label, 'Completed');
      expect(await LocalStore.isTopicCompleted('return-window-basics'), isTrue);
      await dismissSnackBar(tester);

      await backToCategories(tester);
      await openProfileTab(tester);

      expect(
        find.byKey(const ValueKey('learning-progress-overview')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('completed-topics-text')))
            .data,
        '1 of 10',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('topic-progress-percentage')),
            )
            .data,
        '10% complete',
      );
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byKey(const ValueKey('topic-progress-bar')),
            )
            .value,
        closeTo(0.1, 0.001),
      );
      expect(
        find.byKey(const ValueKey('completed-topic-return-window-basics')),
        findsOneWidget,
      );
      expect(find.text('No quiz attempts yet'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await startApp(tester);
      await openProfileTab(tester);

      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('completed-topics-text')))
            .data,
        '1 of 10',
      );
      expect(
        find.byKey(const ValueKey('completed-topic-return-window-basics')),
        findsOneWidget,
      );

      await openLearnTab(tester);
      await tester.tap(
        find.byKey(const ValueKey('topic-return-window-basics')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(completeToggle);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('topic-completed-chip')),
        findsOneWidget,
      );
      expect(tester.widget<AppButton>(completeToggle).label, 'Completed');

      await tester.tap(completeToggle);
      await tester.pumpAndSettle();

      expect(find.text('Topic marked incomplete'), findsOneWidget);
      expect(find.byKey(const ValueKey('topic-completed-chip')), findsNothing);
      expect(
        tester.widget<AppButton>(completeToggle).label,
        'Mark as complete',
      );
      expect(
        await LocalStore.isTopicCompleted('return-window-basics'),
        isFalse,
      );
    },
  );

  testWidgets('Profile displays completed topics and quiz history scores', (
    tester,
  ) async {
    configureTestView(tester);
    SharedPreferences.setMockInitialValues({
      'session_email': 'demo@refundia.local',
      'completed_topics': jsonEncode([
        'return-window-basics',
        'otp-and-fee-requests',
        'unknown-topic',
      ]),
      'quiz_history': jsonEncode([
        {
          'score': 7,
          'total': 10,
          'answered': 10,
          'percentage': 70,
          'completedAt': '2026-12-30T10:15:00.000Z',
        },
        {
          'score': 9,
          'total': 10,
          'answered': 10,
          'percentage': 90,
          'completedAt': '2026-12-29T09:00:00.000Z',
        },
      ]),
    });
    await startApp(tester);
    await openProfileTab(tester);

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('completed-topics-text')))
          .data,
      '2 of 10',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('topic-progress-percentage')))
          .data,
      '20% complete',
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byKey(const ValueKey('topic-progress-bar')),
          )
          .value,
      closeTo(0.2, 0.001),
    );
    expect(
      find.byKey(const ValueKey('completed-topic-return-window-basics')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('completed-topic-otp-and-fee-requests')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('completed-topic-unknown-topic')),
      findsNothing,
    );

    final attempts = find.byKey(const ValueKey('quiz-history-attempts'));
    expect(
      find.descendant(of: attempts, matching: find.text('2')),
      findsOneWidget,
    );
    final best = find.byKey(const ValueKey('quiz-history-best'));
    expect(
      find.descendant(of: best, matching: find.text('90%')),
      findsOneWidget,
    );
    final latest = find.byKey(const ValueKey('quiz-history-latest'));
    expect(
      find.descendant(of: latest, matching: find.text('7/10')),
      findsOneWidget,
    );

    final newestAttempt = find.byKey(const ValueKey('quiz-history-item-0'));
    expect(
      find.descendant(of: newestAttempt, matching: find.text('Attempt 2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: newestAttempt, matching: find.text('7 / 10 correct')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('quiz-history-percentage-0')))
          .data,
      '70%',
    );
    expect(
      (tester
                  .widget<Text>(
                    find.byKey(const ValueKey('quiz-history-date-0')),
                  )
                  .data ??
              '')
          .isNotEmpty,
      isTrue,
    );

    final olderAttempt = find.byKey(const ValueKey('quiz-history-item-1'));
    expect(
      find.descendant(of: olderAttempt, matching: find.text('Attempt 1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: olderAttempt, matching: find.text('9 / 10 correct')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('quiz-history-percentage-1')))
          .data,
      '90%',
    );
  });
}
