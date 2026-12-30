import '../models/refund_category.dart';

class RefundSearchResult {
  const RefundSearchResult({
    required this.category,
    required this.topic,
    required this.topicIndex,
  });

  final RefundCategory category;
  final RefundTopic topic;
  final int topicIndex;
}

abstract final class ContentSearch {
  static List<RefundSearchResult> search(
    List<RefundCategory> categories,
    String query,
  ) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return const [];
    }

    final terms = normalized
        .split(RegExp(r'\s+'))
        .where((term) => term.isNotEmpty)
        .toList();
    final results = <RefundSearchResult>[];

    for (final category in categories) {
      final categoryText = '${category.title} ${category.description}'.toLowerCase();
      for (var index = 0; index < category.topics.length; index++) {
        final topic = category.topics[index];
        final searchable = [
          categoryText,
          topic.title,
          topic.summary,
          ...topic.content,
          for (final section in topic.sections) ...[
            section.heading,
            section.explanation,
            section.example,
          ],
          ...topic.keyPoints,
          topic.reminder,
        ].join(' ').toLowerCase();

        if (terms.every(searchable.contains)) {
          results.add(
            RefundSearchResult(
              category: category,
              topic: topic,
              topicIndex: index,
            ),
          );
        }
      }
    }

    return results;
  }
}
