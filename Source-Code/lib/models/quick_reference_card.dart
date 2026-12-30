import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class QuickReferenceCard {
  const QuickReferenceCard({
    required this.id,
    required this.title,
    required this.explanation,
    required this.remember,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String title;
  final String explanation;
  final String remember;
  final IconData icon;
  final Color accentColor;

  bool get isValid =>
      id.trim().isNotEmpty &&
      title.trim().isNotEmpty &&
      explanation.trim().isNotEmpty;

  factory QuickReferenceCard.fromJson(Map<String, dynamic> json) {
    return QuickReferenceCard(
      id: (json['id'] as String? ?? '').trim(),
      title: (json['title'] as String? ?? '').trim(),
      explanation: (json['explanation'] as String? ?? '').trim(),
      remember: (json['remember'] as String? ?? '').trim(),
      icon: _iconFor(json['icon'] as String? ?? ''),
      accentColor: _colorFor(json['color'] as String? ?? ''),
    );
  }
}

IconData _iconFor(String key) {
  switch (key) {
    case 'receipt_long_rounded':
      return Icons.receipt_long_rounded;
    case 'calendar_month_rounded':
      return Icons.calendar_month_rounded;
    case 'verified_user_rounded':
      return Icons.verified_user_rounded;
    case 'lock_rounded':
      return Icons.lock_rounded;
    case 'money_off_rounded':
      return Icons.money_off_rounded;
    case 'schedule_rounded':
      return Icons.schedule_rounded;
    case 'task_alt_rounded':
      return Icons.task_alt_rounded;
    case 'fact_check_rounded':
      return Icons.fact_check_rounded;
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
