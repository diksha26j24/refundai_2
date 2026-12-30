class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;

  bool get isValid =>
      id.trim().isNotEmpty &&
      prompt.trim().isNotEmpty &&
      options.length >= 2 &&
      options.every((option) => option.trim().isNotEmpty) &&
      correctIndex >= 0 &&
      correctIndex < options.length;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final options = rawOptions is List
        ? rawOptions
            .whereType<String>()
            .map((option) => option.trim())
            .where((option) => option.isNotEmpty)
            .toList()
        : const <String>[];

    final rawCorrectIndex = json['correctIndex'];
    return QuizQuestion(
      id: _stringValue(json['id']),
      prompt: _stringValue(json['prompt']),
      options: options,
      correctIndex: rawCorrectIndex is num ? rawCorrectIndex.toInt() : -1,
    );
  }
}

String _stringValue(dynamic value) {
  return value is String ? value.trim() : '';
}
