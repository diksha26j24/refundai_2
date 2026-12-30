import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:refundia/models/refund_category.dart';
import 'package:refundia/services/content_search.dart';

RefundCategory _category({
  required String id,
  required String title,
  required String description,
  required List<RefundTopic> topics,
}) {
  return RefundCategory(
    id: id,
    title: title,
    description: description,
    icon: Icons.article_rounded,
    accentColor: Colors.blue,
    topics: topics,
  );
}

RefundTopic _topic({
  required String id,
  required String title,
  required String summary,
  required List<String> content,
  required List<TopicSection> sections,
  required List<String> keyPoints,
  required String reminder,
}) {
  return RefundTopic(
    id: id,
    title: title,
    summary: summary,
    readMinutes: 3,
    content: content,
    sections: sections,
    keyPoints: keyPoints,
    reminder: reminder,
  );
}

List<RefundCategory> _fixture() {
  return [
    _category(
      id: 'shopping',
      title: 'Shopping Guide',
      description: 'Orders and returns',
      topics: [
        _topic(
          id: 'topic-a',
          title: 'Return Window Basics',
          summary: 'Know the delivery deadline',
          content: ['Keep order proof'],
          sections: const [
            TopicSection(
              heading: 'Practical steps',
              explanation: 'Check calendar rules',
              example: 'Request a refund before day seven',
            ),
          ],
          keyPoints: ['Save the receipt'],
          reminder: 'Never share codes',
        ),
        _topic(
          id: 'topic-b',
          title: 'Damaged Parcel',
          summary: 'Photograph packaging',
          content: ['Report wrong items'],
          sections: const [
            TopicSection(
              heading: 'Damage evidence',
              explanation: 'Take clear photos',
              example: 'Upload images to support',
            ),
          ],
          keyPoints: ['Keep the box'],
          reminder: 'No fee needed',
        ),
      ],
    ),
    _category(
      id: 'travel',
      title: 'Travel Bookings',
      description: 'Trips and cancellations',
      topics: [
        _topic(
          id: 'topic-c',
          title: 'Cancelled Flights',
          summary: 'Check airline policy',
          content: ['Ask for written confirmation'],
          sections: const [
            TopicSection(
              heading: 'Cancellation proof',
              explanation: 'Save the airline notice',
              example: 'Screenshot the cancellation',
            ),
          ],
          keyPoints: ['Note the reference number'],
          reminder: 'Use official support',
        ),
      ],
    ),
    _category(
      id: 'empty',
      title: 'Empty Category',
      description: 'No topics yet',
      topics: const [],
    ),
  ];
}

List<String> _ids(List<RefundSearchResult> results) {
  return results.map((result) => result.topic.id).toList();
}

void main() {
  group('ContentSearch.search', () {
    test('returns no results for blank or unmatched queries', () {
      final categories = _fixture();

      expect(ContentSearch.search(categories, ''), isEmpty);
      expect(ContentSearch.search(categories, '   '), isEmpty);
      expect(ContentSearch.search(categories, '\t\n'), isEmpty);
      expect(ContentSearch.search(categories, 'unlikely-xyz-topic'), isEmpty);
      expect(ContentSearch.search(const [], 'refund'), isEmpty);
    });

    test('matches titles, summaries, content, sections, key points, and reminders', () {
      final categories = _fixture();

      expect(_ids(ContentSearch.search(categories, 'RETURN WINDOW')), ['topic-a']);
      expect(_ids(ContentSearch.search(categories, 'photograph packaging')), ['topic-b']);
      expect(_ids(ContentSearch.search(categories, 'order proof')), ['topic-a']);
      expect(_ids(ContentSearch.search(categories, 'PRACTICAL STEPS')), ['topic-a']);
      expect(_ids(ContentSearch.search(categories, 'calendar rules')), ['topic-a']);
      expect(_ids(ContentSearch.search(categories, 'upload images')), ['topic-b']);
      expect(_ids(ContentSearch.search(categories, 'save the receipt')), ['topic-a']);
      expect(_ids(ContentSearch.search(categories, 'NEVER SHARE CODES')), ['topic-a']);
      expect(_ids(ContentSearch.search(categories, 'cancellation proof')), ['topic-c']);
      expect(_ids(ContentSearch.search(categories, 'official support')), ['topic-c']);
    });

    test('matches category titles and descriptions for every topic in that category', () {
      final categories = _fixture();

      expect(
        _ids(ContentSearch.search(categories, 'shopping guide')),
        ['topic-a', 'topic-b'],
      );
      expect(
        _ids(ContentSearch.search(categories, 'orders and returns')),
        ['topic-a', 'topic-b'],
      );
      expect(_ids(ContentSearch.search(categories, 'travel bookings')), ['topic-c']);
      expect(_ids(ContentSearch.search(categories, 'no topics yet')), isEmpty);
    });

    test('requires all whitespace-separated terms in the same topic', () {
      final categories = _fixture();

      expect(_ids(ContentSearch.search(categories, 'refund receipt')), ['topic-a']);
      expect(
        _ids(ContentSearch.search(categories, '  receipt   refund  ')),
        ['topic-a'],
      );
      expect(ContentSearch.search(categories, 'refund packaging'), isEmpty);
      expect(ContentSearch.search(categories, 'refund cancellation'), isEmpty);
      expect(_ids(ContentSearch.search(categories, 'calendar refund')), ['topic-a']);
    });

    test('returns category and topic references with topic indexes in content order', () {
      final categories = _fixture();

      final shoppingResults = ContentSearch.search(categories, 'shopping');
      expect(shoppingResults, hasLength(2));
      expect(shoppingResults[0].category, same(categories[0]));
      expect(shoppingResults[0].topic, same(categories[0].topics[0]));
      expect(shoppingResults[0].topicIndex, 0);
      expect(shoppingResults[1].category, same(categories[0]));
      expect(shoppingResults[1].topic, same(categories[0].topics[1]));
      expect(shoppingResults[1].topicIndex, 1);

      final proofResults = ContentSearch.search(categories, 'proof');
      expect(
        proofResults.map((result) => result.topic.id).toList(),
        ['topic-a', 'topic-c'],
      );
      expect(proofResults[0].category.id, 'shopping');
      expect(proofResults[0].topicIndex, 0);
      expect(proofResults[1].category.id, 'travel');
      expect(proofResults[1].topicIndex, 0);
    });
  });
}
