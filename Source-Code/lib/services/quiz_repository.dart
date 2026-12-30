import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/quiz_question.dart';

class QuizRepository {
  const QuizRepository();

  static const String assetPath = 'assets/content/quiz_questions.json';

  Future<List<QuizQuestion>> loadQuestions() async {
    final data = await rootBundle.load(assetPath);
    final raw = utf8.decode(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Quiz content root must be a JSON object.');
    }

    final rawQuestions = decoded['questions'];
    if (rawQuestions is! List) {
      throw const FormatException('Quiz content must include a questions list.');
    }

    return rawQuestions
        .whereType<Map<String, dynamic>>()
        .map(QuizQuestion.fromJson)
        .where((question) => question.isValid)
        .toList();
  }
}
