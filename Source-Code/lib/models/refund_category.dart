import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class TopicSection {
  const TopicSection({
    required this.heading,
    required this.explanation,
    required this.example,
  });

  final String heading;
  final String explanation;
  final String example;

  factory TopicSection.fromJson(Map<String, dynamic> json) {
    return TopicSection(
      heading: json['heading'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      example: json['example'] as String? ?? '',
    );
  }
}

class RefundTopic {
  const RefundTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.readMinutes,
    required this.content,
    required this.sections,
    required this.keyPoints,
    required this.reminder,
  });

  final String id;
  final String title;
  final String summary;
  final int readMinutes;
  final List<String> content;
  final List<TopicSection> sections;
  final List<String> keyPoints;
  final String reminder;

  factory RefundTopic.fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'];
    return RefundTopic(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled topic',
      summary: json['summary'] as String? ?? '',
      readMinutes: (json['readMinutes'] as num?)?.toInt() ?? 2,
      content: _stringList(json['content']),
      sections: rawSections is List
          ? rawSections
              .whereType<Map<String, dynamic>>()
              .map(TopicSection.fromJson)
              .where((section) => section.heading.isNotEmpty && section.explanation.isNotEmpty)
              .toList()
          : const [],
      keyPoints: _stringList(json['keyPoints']),
      reminder: json['reminder'] as String? ?? '',
    );
  }
}

class RefundCategory {
  const RefundCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.topics,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final List<RefundTopic> topics;

  factory RefundCategory.fromJson(Map<String, dynamic> json) {
    final rawTopics = json['topics'];
    return RefundCategory(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled category',
      description: json['description'] as String? ?? '',
      icon: _iconFor(json['icon'] as String? ?? ''),
      accentColor: _colorFor(json['color'] as String? ?? ''),
      topics: rawTopics is List
          ? rawTopics
              .whereType<Map<String, dynamic>>()
              .map(RefundTopic.fromJson)
              .toList()
          : const [],
    );
  }
}

List<String> _stringList(dynamic raw) {
  if (raw is! List) {
    return const [];
  }
  return raw
      .whereType<String>()
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
}

IconData _iconFor(String key) {
  switch (key) {
    case 'shopping_bag_rounded':
      return Icons.shopping_bag_rounded;
    case 'flight_takeoff_rounded':
      return Icons.flight_takeoff_rounded;
    case 'subscriptions_rounded':
      return Icons.subscriptions_rounded;
    case 'shield_rounded':
      return Icons.shield_rounded;
    default:
      return Icons.article_rounded;
  }
}

Color _colorFor(String key) {
  switch (key) {
    case 'blue':
      return AppColors.seed;
    case 'teal':
      return AppColors.info;
    case 'amber':
      return AppColors.warning;
    case 'red':
      return AppColors.danger;
    case 'green':
      return AppColors.success;
    default:
      return AppColors.seed;
  }
}
