import 'package:flutter_test/flutter_test.dart';
import 'package:refundia/models/quiz_question.dart';
import 'package:refundia/services/quiz_session.dart';

const _questions = [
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
  QuizQuestion(
    id: 'q4',
    prompt: 'Question four',
    options: ['A', 'B'],
    correctIndex: 1,
  ),
];

void main() {
  group('QuizResult', () {
    test('calculates incorrect answers and rounded percentages', () {
      const result = QuizResult(score: 7, total: 10, answered: 10);
      expect(result.incorrect, 3);
      expect(result.percentage, 70);

      expect(const QuizResult(score: 2, total: 3, answered: 3).percentage, 67);
      expect(const QuizResult(score: 1, total: 3, answered: 3).percentage, 33);
      expect(const QuizResult(score: 1, total: 8, answered: 8).percentage, 13);
      expect(const QuizResult(score: 0, total: 3, answered: 3).percentage, 0);
      expect(const QuizResult(score: 3, total: 3, answered: 3).percentage, 100);
    });

    test('handles an empty quiz without dividing by zero', () {
      const result = QuizResult(score: 0, total: 0, answered: 0);
      expect(result.incorrect, 0);
      expect(result.percentage, 0);
    });
  });

  group('QuizSession', () {
    test('tracks initial state, progress, and navigation boundaries', () {
      final session = QuizSession(_questions);

      expect(session.currentIndex, 0);
      expect(session.totalQuestions, 4);
      expect(session.answeredCount, 0);
      expect(session.remainingCount, 4);
      expect(session.isFirst, isTrue);
      expect(session.isLast, isFalse);
      expect(session.isComplete, isFalse);
      expect(session.currentSelection, isNull);
      expect(session.questionProgress, closeTo(0.25, 0.0001));
      expect(session.answerProgress, 0);

      session.goToPrevious();
      expect(session.currentIndex, 0);

      session.goTo(-1);
      expect(session.currentIndex, 0);
      session.goTo(99);
      expect(session.currentIndex, 0);

      session.goTo(2);
      expect(session.currentIndex, 2);
      expect(session.questionProgress, closeTo(0.75, 0.0001));

      session.goTo(3);
      expect(session.isLast, isTrue);
      session.goToNext();
      expect(session.currentIndex, 3);

      session.goToPrevious();
      expect(session.currentIndex, 2);
      session.goToNext();
      expect(session.currentIndex, 3);
    });

    test('selects valid answers, ignores invalid options, and tracks completion', () {
      final session = QuizSession(_questions);

      session.selectAnswer(-1);
      session.selectAnswer(99);
      expect(session.answeredCount, 0);
      expect(session.currentSelection, isNull);

      session.selectAnswer(1);
      expect(session.currentSelection, 1);
      expect(session.answeredCount, 1);
      expect(session.remainingCount, 3);
      expect(session.isAnswered(0), isTrue);
      expect(session.answerFor(0), 1);
      expect(session.answerProgress, closeTo(0.25, 0.0001));

      session.selectAnswer(0);
      expect(session.currentSelection, 0);
      expect(session.answeredCount, 1);

      session.goToNext();
      session.selectAnswer(2);
      session.goToNext();
      session.selectAnswer(0);
      expect(session.answeredCount, 3);
      expect(session.isComplete, isFalse);

      session.goToNext();
      session.selectAnswer(1);
      expect(session.answeredCount, 4);
      expect(session.remainingCount, 0);
      expect(session.isComplete, isTrue);
      expect(session.answerProgress, closeTo(1, 0.0001));
    });

    test('calculates perfect, partial, and unanswered scores', () {
      final perfect = QuizSession(_questions);
      for (var index = 0; index < _questions.length; index++) {
        perfect.goTo(index);
        perfect.selectAnswer(_questions[index].correctIndex);
      }
      final perfectResult = perfect.calculateResult();
      expect(perfectResult.score, 4);
      expect(perfectResult.total, 4);
      expect(perfectResult.answered, 4);
      expect(perfectResult.incorrect, 0);
      expect(perfectResult.percentage, 100);

      final partial = QuizSession(_questions);
      partial.selectAnswer(1);
      partial.goToNext();
      partial.selectAnswer(0);
      partial.goToNext();
      partial.selectAnswer(0);
      final partialResult = partial.calculateResult();
      expect(partialResult.score, 2);
      expect(partialResult.total, 4);
      expect(partialResult.answered, 3);
      expect(partialResult.incorrect, 2);
      expect(partialResult.percentage, 50);

      final unanswered = QuizSession(_questions);
      unanswered.selectAnswer(1);
      final unansweredResult = unanswered.calculateResult();
      expect(unansweredResult.score, 1);
      expect(unansweredResult.total, 4);
      expect(unansweredResult.answered, 1);
      expect(unansweredResult.incorrect, 3);
      expect(unansweredResult.percentage, 25);
    });

    test('updates the score when an answer is changed and resets all state', () {
      final session = QuizSession(_questions);

      session.selectAnswer(1);
      session.goToNext();
      session.selectAnswer(0);
      session.goToNext();
      session.selectAnswer(0);
      expect(session.score, 2);

      session.goTo(1);
      session.selectAnswer(2);
      expect(session.score, 3);
      expect(session.answerFor(1), 2);

      session.reset();
      expect(session.currentIndex, 0);
      expect(session.answeredCount, 0);
      expect(session.remainingCount, 4);
      expect(session.currentSelection, isNull);
      expect(session.isAnswered(0), isFalse);
      expect(session.isComplete, isFalse);
      expect(session.score, 0);
      expect(session.questionProgress, closeTo(0.25, 0.0001));
      expect(session.answerProgress, 0);
    });

    test('handles an empty question list safely', () {
      final session = QuizSession(const []);

      expect(session.totalQuestions, 0);
      expect(session.currentIndex, 0);
      expect(session.answeredCount, 0);
      expect(session.remainingCount, 0);
      expect(session.isFirst, isTrue);
      expect(session.isLast, isTrue);
      expect(session.isComplete, isFalse);
      expect(session.questionProgress, 0);
      expect(session.answerProgress, 0);

      session.selectAnswer(0);
      session.goTo(0);
      session.goToNext();
      session.goToPrevious();
      expect(session.answeredCount, 0);
      expect(session.currentIndex, 0);

      final result = session.calculateResult();
      expect(result.score, 0);
      expect(result.total, 0);
      expect(result.answered, 0);
      expect(result.incorrect, 0);
      expect(result.percentage, 0);
    });
  });

  group('QuizQuestion', () {
    test('validates ids, prompts, options, and correct answers', () {
      const valid = QuizQuestion(
        id: ' q1 ',
        prompt: ' A prompt ',
        options: ['One', 'Two'],
        correctIndex: 1,
      );
      expect(valid.isValid, isTrue);

      expect(
        const QuizQuestion(
          id: '',
          prompt: 'Prompt',
          options: ['One', 'Two'],
          correctIndex: 0,
        ).isValid,
        isFalse,
      );
      expect(
        const QuizQuestion(
          id: 'q1',
          prompt: '   ',
          options: ['One', 'Two'],
          correctIndex: 0,
        ).isValid,
        isFalse,
      );
      expect(
        const QuizQuestion(
          id: 'q1',
          prompt: 'Prompt',
          options: ['One'],
          correctIndex: 0,
        ).isValid,
        isFalse,
      );
      expect(
        const QuizQuestion(
          id: 'q1',
          prompt: 'Prompt',
          options: ['One', '   '],
          correctIndex: 0,
        ).isValid,
        isFalse,
      );
      expect(
        const QuizQuestion(
          id: 'q1',
          prompt: 'Prompt',
          options: ['One', 'Two'],
          correctIndex: -1,
        ).isValid,
        isFalse,
      );
      expect(
        const QuizQuestion(
          id: 'q1',
          prompt: 'Prompt',
          options: ['One', 'Two'],
          correctIndex: 2,
        ).isValid,
        isFalse,
      );
    });

    test('parses JSON defensively and trims valid values', () {
      final parsed = QuizQuestion.fromJson({
        'id': ' q1 ',
        'prompt': ' Prompt ',
        'options': [' One ', '', 42, ' Two '],
        'correctIndex': 1.0,
      });

      expect(parsed.id, 'q1');
      expect(parsed.prompt, 'Prompt');
      expect(parsed.options, ['One', 'Two']);
      expect(parsed.correctIndex, 1);
      expect(parsed.isValid, isTrue);

      final invalid = QuizQuestion.fromJson({
        'id': 7,
        'prompt': null,
        'options': 'not-a-list',
        'correctIndex': '1',
      });
      expect(invalid.id, '');
      expect(invalid.prompt, '');
      expect(invalid.options, isEmpty);
      expect(invalid.correctIndex, -1);
      expect(invalid.isValid, isFalse);
    });
  });
}
