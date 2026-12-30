class QuizResultRecord {
  const QuizResultRecord({
    required this.score,
    required this.total,
    required this.answered,
    required this.percentage,
    required this.completedAt,
  });

  final int score;
  final int total;
  final int answered;
  final int percentage;
  final DateTime completedAt;

  int get incorrect => total - score;

  bool get isValid =>
      total > 0 &&
      score >= 0 &&
      score <= total &&
      answered >= 0 &&
      answered <= total &&
      percentage >= 0 &&
      percentage <= 100 &&
      completedAt.millisecondsSinceEpoch > 0;

  factory QuizResultRecord.fromJson(Map<String, dynamic> json) {
    final rawCompletedAt = json['completedAt'];
    final completedAt = rawCompletedAt is String
        ? DateTime.tryParse(rawCompletedAt)
        : null;

    return QuizResultRecord(
      score: _intValue(json['score'], -1),
      total: _intValue(json['total'], 0),
      answered: _intValue(json['answered'], -1),
      percentage: _intValue(json['percentage'], -1),
      completedAt: completedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'total': total,
      'answered': answered,
      'percentage': percentage,
      'completedAt': completedAt.toIso8601String(),
    };
  }
}

int _intValue(dynamic value, int fallback) {
  return value is num ? value.toInt() : fallback;
}
