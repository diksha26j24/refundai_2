import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';
import 'package:refundia/models/quiz_question.dart';
import 'package:refundia/models/quiz_result_record.dart';
import 'package:refundia/services/local_store.dart';
import 'package:refundia/services/quiz_repository.dart';
import 'package:refundia/services/quiz_session.dart';
import 'package:refundia/widgets/app_button.dart';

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

void configureTestView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> waitForQuizContent(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

Future<void> openQuizTab(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'session_email': 'demo@refundia.local'});
  await tester.pumpWidget(const RefundiaApp());
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Quiz'));
  await waitForQuizContent(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Quiz repository loads offline questions with valid answers', () async {
    final questions = await const QuizRepository().loadQuestions();

    expect(questions.length, 10);
    expect(questions.map((question) => question.id).toSet().length, 10);
    for (final question in questions) {
      expect(question.prompt, isNotEmpty);
      expect(question.options.length, 4);
      expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
      expect(question.isValid, isTrue);
    }
  });

  test('Quiz session tracks selection, navigation, progress, score, and reset', () {
    const questions = [
      QuizQuestion(
        id: 'q1',
        prompt: 'Question one',
        options: ['A', 'B', 'C'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'q2',
        prompt: 'Question two',
        options: ['A', 'B', 'C'],
        correctIndex: 2,
      ),
      QuizQuestion(
        id: 'q3',
        prompt: 'Question three',
        options: ['A', 'B', 'C'],
        correctIndex: 0,
      ),
    ];
    final session = QuizSession(questions);

    expect(session.currentIndex, 0);
    expect(session.totalQuestions, 3);
    expect(session.answeredCount, 0);
    expect(session.remainingCount, 3);
    expect(session.isFirst, isTrue);
    expect(session.isLast, isFalse);
    expect(session.isComplete, isFalse);
    expect(session.questionProgress, closeTo(1 / 3, 0.0001));
    expect(session.answerProgress, 0);

    session.selectAnswer(1);
    session.selectAnswer(99);
    expect(session.currentSelection, 1);
    expect(session.answeredCount, 1);
    expect(session.isAnswered(0), isTrue);
    expect(session.answerProgress, closeTo(1 / 3, 0.0001));

    session.goToPrevious();
    expect(session.currentIndex, 0);

    session.goToNext();
    expect(session.currentIndex, 1);
    expect(session.questionProgress, closeTo(2 / 3, 0.0001));
    session.selectAnswer(2);

    session.goTo(2);
    session.selectAnswer(0);
    session.goTo(99);
    session.goToNext();
    expect(session.currentIndex, 2);
    expect(session.isLast, isTrue);
    expect(session.isComplete, isTrue);
    expect(session.questionProgress, closeTo(1, 0.0001));
    expect(session.answerProgress, closeTo(1, 0.0001));

    final perfect = session.calculateResult();
    expect(perfect.score, 3);
    expect(perfect.incorrect, 0);
    expect(perfect.percentage, 100);
    expect(perfect.answered, 3);

    session.goTo(1);
    session.selectAnswer(0);
    expect(session.answerFor(1), 0);
    final changed = session.calculateResult();
    expect(changed.score, 2);
    expect(changed.incorrect, 1);
    expect(changed.percentage, 67);

    session.reset();
    expect(session.currentIndex, 0);
    expect(session.answeredCount, 0);
    expect(session.currentSelection, isNull);
    expect(session.isComplete, isFalse);
    expect(session.score, 0);
    expect(session.questionProgress, closeTo(1 / 3, 0.0001));
  });

  test('LocalStore saves and restores the latest quiz result', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await LocalStore.getLastQuizResult(), isNull);

    final completedAt = DateTime.utc(2026, 12, 30, 10, 15);
    final record = QuizResultRecord(
      score: 8,
      total: 10,
      answered: 10,
      percentage: 80,
      completedAt: completedAt,
    );
    await LocalStore.saveQuizResult(record);

    final stored = await LocalStore.getLastQuizResult();
    expect(stored, isNotNull);
    expect(stored!.score, 8);
    expect(stored.total, 10);
    expect(stored.answered, 10);
    expect(stored.percentage, 80);
    expect(stored.incorrect, 2);
    expect(stored.completedAt, completedAt);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('last_quiz_result'), contains('"percentage":80'));
  });

  test('LocalStore ignores malformed or invalid quiz results', () async {
    SharedPreferences.setMockInitialValues({'last_quiz_result': 'not-json'});
    expect(await LocalStore.getLastQuizResult(), isNull);

    SharedPreferences.setMockInitialValues({
      'last_quiz_result':
          '{"score":12,"total":10,"answered":10,"percentage":120,"completedAt":"2026-12-30T10:15:00.000Z"}',
    });
    expect(await LocalStore.getLastQuizResult(), isNull);
  });

  testWidgets('Offline quiz supports selection, navigation, progress, scoring, and retry', (tester) async {
    configureTestView(tester);
    await openQuizTab(tester);

    expect(find.text('Refund awareness quiz'), findsOneWidget);
    expect(find.text('10 multiple-choice questions'), findsOneWidget);
    expect(find.text('No internet connection needed.'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-start-button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('quiz-start-button')));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 10'), findsOneWidget);
    expect(find.text('0/10 answered'), findsOneWidget);
    var progressBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('quiz-progress-bar')),
    );
    expect(progressBar.value, closeTo(0.1, 0.001));

    var previousButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('quiz-previous-button')),
    );
    expect(previousButton.onPressed, isNull);
    var nextButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('quiz-next-button')),
    );
    expect(nextButton.onPressed, isNotNull);

    final firstWrongOption = find.byKey(
      const ValueKey('quiz-option-return-window-basics-0'),
    );
    await tester.tap(firstWrongOption);
    await tester.pumpAndSettle();

    expect(find.text('1/10 answered'), findsOneWidget);
    expect(
      find.descendant(
        of: firstWrongOption,
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('quiz-next-button')));
    await tester.pumpAndSettle();

    expect(find.text('Question 2 of 10'), findsOneWidget);
    progressBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('quiz-progress-bar')),
    );
    expect(progressBar.value, closeTo(0.2, 0.001));

    final secondCorrectOption = find.byKey(
      const ValueKey('quiz-option-damaged-or-wrong-item-0'),
    );
    await tester.tap(secondCorrectOption);
    await tester.pumpAndSettle();
    expect(find.text('2/10 answered'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('quiz-previous-button')));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 10'), findsOneWidget);
    expect(find.text('2/10 answered'), findsOneWidget);
    expect(
      find.descendant(
        of: firstWrongOption,
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('quiz-option-return-window-basics-2')),
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('quiz-nav-10')));
    await tester.pumpAndSettle();

    expect(find.text('Question 10 of 10'), findsOneWidget);
    expect(find.text('2/10 answered'), findsOneWidget);
    expect(find.text('Answer all questions to finish. 8 remaining.'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-incomplete-hint')), findsOneWidget);
    progressBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('quiz-progress-bar')),
    );
    expect(progressBar.value, closeTo(1, 0.001));

    nextButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('quiz-next-button')),
    );
    expect(nextButton.label, 'Finish quiz');
    expect(nextButton.onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('quiz-nav-3')));
    await tester.pumpAndSettle();
    expect(find.text('Question 3 of 10'), findsOneWidget);

    const correctAnswers = <String, int>{
      'refund-delays': 2,
      'cancellation-charges': 0,
      'delayed-or-cancelled-trips': 3,
      'unexpected-auto-renewals': 2,
      'duplicate-or-wrong-charges': 1,
      'fake-refund-links': 3,
      'otp-and-fee-requests': 1,
      'safe-complaint-habits': 3,
    };
    var questionNumber = 3;
    for (final entry in correctAnswers.entries) {
      final option = find.byKey(ValueKey('quiz-option-${entry.key}-${entry.value}'));
      await tester.tap(option);
      await tester.pumpAndSettle();
      if (questionNumber < 10) {
        await tester.tap(find.byKey(const ValueKey('quiz-next-button')));
        await tester.pumpAndSettle();
        questionNumber++;
      }
    }

    expect(find.text('Question 10 of 10'), findsOneWidget);
    expect(find.text('10/10 answered'), findsOneWidget);
    expect(find.text('All questions answered. Ready to see your score.'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-ready-hint')), findsOneWidget);

    nextButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('quiz-next-button')),
    );
    expect(nextButton.onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('quiz-next-button')));
    await tester.pumpAndSettle();

    expect(find.text('Quiz complete!'), findsOneWidget);
    expect(find.text('9 / 10'), findsOneWidget);
    expect(find.text('90%'), findsOneWidget);
    expect(find.text('Excellent work!'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('quiz-result-correct'))).data,
      '9',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('quiz-result-incorrect'))).data,
      '1',
    );
    expect(find.text('10 of 10 questions answered'), findsOneWidget);
    final resultProgress = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('quiz-result-progress')),
    );
    expect(resultProgress.value, closeTo(0.9, 0.001));

    expect(find.text('Correct answers'), findsOneWidget);
    expect(find.text('Incorrect answers'), findsOneWidget);
    expect(find.text('9 questions answered correctly'), findsOneWidget);
    expect(find.text('1 question needs another look'), findsOneWidget);

    final incorrectReview = find.byKey(
      const ValueKey('quiz-review-incorrect-return-window-basics'),
    );
    await tester.ensureVisible(incorrectReview);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: incorrectReview,
        matching: find.text('Your answer: From the order date'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: incorrectReview,
        matching: find.text('Correct answer: From the delivery date'),
      ),
      findsOneWidget,
    );

    final correctReview = find.byKey(
      const ValueKey('quiz-review-correct-damaged-or-wrong-item'),
    );
    await tester.ensureVisible(correctReview);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: correctReview,
        matching: find.text(
          'Correct answer: Photograph the item, packaging, and shipping label',
        ),
      ),
      findsOneWidget,
    );

    final stored = await LocalStore.getLastQuizResult();
    expect(stored, isNotNull);
    expect(stored!.score, 9);
    expect(stored.total, 10);
    expect(stored.answered, 10);
    expect(stored.percentage, 90);
    expect(stored.incorrect, 1);
    expect(stored.completedAt.millisecondsSinceEpoch, greaterThan(0));

    final history = await LocalStore.getQuizHistory();
    expect(history.length, 1);
    expect(history.first.score, 9);
    expect(history.first.percentage, 90);

    final retryButton = find.byKey(const ValueKey('quiz-retry-button'));
    await tester.ensureVisible(retryButton);
    await tester.pumpAndSettle();
    await tester.tap(retryButton);
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 10'), findsOneWidget);
    expect(find.text('0/10 answered'), findsOneWidget);
    expect(
      tester.widget<LinearProgressIndicator>(
        find.byKey(const ValueKey('quiz-progress-bar')),
      ).value,
      closeTo(0.1, 0.001),
    );
  });

  testWidgets('Saved result loads after restart and dashboard button returns home', (tester) async {
    configureTestView(tester);
    SharedPreferences.setMockInitialValues({
      'session_email': 'demo@refundia.local',
      'last_quiz_result':
          '{"score":8,"total":10,"answered":10,"percentage":80,"completedAt":"2026-12-30T10:15:00.000Z"}',
    });
    await tester.pumpWidget(const RefundiaApp());
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quiz'));
    await waitForQuizContent(tester);

    expect(find.text('Last attempt'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-last-result')), findsOneWidget);
    await waitForQuizContent(tester);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('quiz-last-result-score')))
          .data,
      '8 / 10 (80%)',
    );
    expect(find.text('2 incorrect • Saved on this device'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('quiz-start-button')));
    await tester.pumpAndSettle();

    var questionNumber = 1;
    for (final entry in allCorrectAnswers.entries) {
      await tester.tap(
        find.byKey(ValueKey('quiz-option-${entry.key}-${entry.value}')),
      );
      await tester.pumpAndSettle();
      if (questionNumber < 10) {
        await tester.tap(find.byKey(const ValueKey('quiz-next-button')));
        await tester.pumpAndSettle();
        questionNumber++;
      }
    }

    expect(find.text('10/10 answered'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quiz-next-button')));
    await tester.pumpAndSettle();

    expect(find.text('Quiz complete!'), findsOneWidget);
    expect(find.text('10 / 10'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Excellent work!'), findsOneWidget);
    expect(
      find.text('No incorrect answers. Every question was answered correctly.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quiz-review-correct-return-window-basics')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quiz-review-incorrect-return-window-basics')),
      findsNothing,
    );

    final stored = await LocalStore.getLastQuizResult();
    expect(stored, isNotNull);
    expect(stored!.score, 10);
    expect(stored.percentage, 100);
    expect(stored.incorrect, 0);

    final history = await LocalStore.getQuizHistory();
    expect(history.length, 2);
    expect(history[0].score, 10);
    expect(history[0].percentage, 100);
    expect(history[1].score, 8);
    expect(history[1].percentage, 80);

    final dashboardButton = find.byKey(
      const ValueKey('quiz-dashboard-button'),
    );
    await tester.ensureVisible(dashboardButton);
    await tester.pumpAndSettle();
    await tester.tap(dashboardButton);
    await tester.pumpAndSettle();

    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);
    expect(find.text('Guided refund topics'), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await waitForQuizContent(tester);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('quiz-last-result-score')))
          .data,
      '10 / 10 (100%)',
    );
    expect(find.text('0 incorrect • Saved on this device'), findsOneWidget);
  });
}
