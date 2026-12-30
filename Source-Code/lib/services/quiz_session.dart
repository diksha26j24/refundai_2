import '../models/quiz_question.dart';

class QuizResult {
  const QuizResult({
    required this.score,
    required this.total,
    required this.answered,
  });

  final int score;
  final int total;
  final int answered;

  int get incorrect => total - score;
  int get percentage => total == 0 ? 0 : ((score / total) * 100).round();
}

class QuizSession {
  QuizSession(this.questions)
      : _selectedAnswers = List<int?>.filled(questions.length, null);

  final List<QuizQuestion> questions;
  final List<int?> _selectedAnswers;
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;
  int get totalQuestions => questions.length;
  int get answeredCount =>
      _selectedAnswers.where((answer) => answer != null).length;
  int get remainingCount => totalQuestions - answeredCount;
  bool get isFirst => _currentIndex == 0;
  bool get isLast =>
      totalQuestions == 0 ? true : _currentIndex == totalQuestions - 1;
  bool get isComplete =>
      totalQuestions > 0 && answeredCount == totalQuestions;
  QuizQuestion get currentQuestion => questions[_currentIndex];
  int? get currentSelection => _selectedAnswers[_currentIndex];

  double get questionProgress =>
      totalQuestions == 0 ? 0 : (_currentIndex + 1) / totalQuestions;
  double get answerProgress =>
      totalQuestions == 0 ? 0 : answeredCount / totalQuestions;

  bool isAnswered(int index) => _selectedAnswers[index] != null;

  int? answerFor(int index) => _selectedAnswers[index];

  void selectAnswer(int optionIndex) {
    if (totalQuestions == 0) {
      return;
    }
    if (optionIndex < 0 || optionIndex >= currentQuestion.options.length) {
      return;
    }
    _selectedAnswers[_currentIndex] = optionIndex;
  }

  void goTo(int index) {
    if (index < 0 || index >= totalQuestions) {
      return;
    }
    _currentIndex = index;
  }

  void goToNext() {
    if (!isLast) {
      _currentIndex++;
    }
  }

  void goToPrevious() {
    if (!isFirst) {
      _currentIndex--;
    }
  }

  int get score {
    var correct = 0;
    for (var index = 0; index < questions.length; index++) {
      if (_selectedAnswers[index] == questions[index].correctIndex) {
        correct++;
      }
    }
    return correct;
  }

  QuizResult calculateResult() {
    return QuizResult(
      score: score,
      total: totalQuestions,
      answered: answeredCount,
    );
  }

  void reset() {
    _currentIndex = 0;
    _selectedAnswers.fillRange(0, _selectedAnswers.length, null);
  }
}
