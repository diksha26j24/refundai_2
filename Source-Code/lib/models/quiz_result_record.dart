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
      score: (json['score'] as num?)?.toInt() ?? -1,
      total: (json['total'] as num?)?.toInt() ?? 0,
      answered: (json['answered'] as num?)?.toInt() ?? -1,
      percentage: (json['percentage'] as num?)?.toInt() ?? -1,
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
