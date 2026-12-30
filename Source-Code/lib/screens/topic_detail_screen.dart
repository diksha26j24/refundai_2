import 'package:material_ui/material_ui.dart';

import '../models/refund_category.dart';
import '../services/local_store.dart';
import '../theme/app_spacing.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_section_header.dart';

class TopicDetailScreen extends StatefulWidget {
  const TopicDetailScreen({
    super.key,
    required this.category,
    required this.topicIndex,
  });

  final RefundCategory category;
  final int topicIndex;

  @override
  State<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends State<TopicDetailScreen> {
  bool _bookmarked = false;
  bool _bookmarkLoading = true;
  bool _completed = false;
  bool _completionLoading = true;

  RefundCategory get category => widget.category;
  int get topicIndex => widget.topicIndex;
  RefundTopic get topic => category.topics[topicIndex];

  @override
  void initState() {
    super.initState();
    _loadBookmark();
    _loadCompletion();
  }

  Future<void> _loadBookmark() async {
    final bookmarked = await LocalStore.isTopicBookmarked(topic.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _bookmarked = bookmarked;
      _bookmarkLoading = false;
    });
  }

  Future<void> _loadCompletion() async {
    final completed = await LocalStore.isTopicCompleted(topic.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _completed = completed;
      _completionLoading = false;
    });
  }

  Future<void> _toggleCompletion() async {
    final completed = await LocalStore.toggleTopicCompleted(topic.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _completed = completed;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            completed ? 'Topic marked complete' : 'Topic marked incomplete',
          ),
        ),
      );
  }

  Future<void> _toggleBookmark() async {
    final bookmarked = await LocalStore.toggleBookmark(topic.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _bookmarked = bookmarked;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(bookmarked ? 'Topic bookmarked' : 'Bookmark removed'),
        ),
      );
  }

  void _openTopic(BuildContext context, int index) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TopicDetailScreen(
          category: category,
          topicIndex: index,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hasPrevious = topicIndex > 0;
    final hasNext = topicIndex < category.topics.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          category.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            key: const ValueKey('bookmark-toggle'),
            tooltip: _bookmarked ? 'Remove bookmark' : 'Bookmark topic',
            onPressed: _bookmarkLoading ? null : _toggleBookmark,
            icon: Icon(
              _bookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: category.accentColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(
                          category.icon,
                          size: AppSizes.iconLg,
                          color: category.accentColor,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.title.toUpperCase(),
                              style: textTheme.labelSmall?.copyWith(
                                color: category.accentColor,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(topic.title, style: textTheme.headlineSmall),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              topic.summary,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      _MetaChip(
                        icon: Icons.schedule_rounded,
                        label: '${topic.readMinutes} min read',
                      ),
                      const _MetaChip(
                        icon: Icons.offline_bolt_rounded,
                        label: 'Available offline',
                      ),
                      if (_completed)
                        _MetaChip(
                          key: const ValueKey('topic-completed-chip'),
                          icon: Icons.check_circle_rounded,
                          label: 'Completed',
                        ),
                    ],
                  ),
                  if (topic.content.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    const AppSectionHeader(title: 'Overview'),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var index = 0; index < topic.content.length; index++) ...[
                            Text(topic.content[index], style: textTheme.bodyLarge),
                            if (index < topic.content.length - 1)
                              const SizedBox(height: AppSpacing.md),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (topic.sections.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    const AppSectionHeader(
                      title: 'Explanation & examples',
                      subtitle: 'Understand the rule, then see how it applies in practice',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (var index = 0; index < topic.sections.length; index++) ...[
                      _ExplanationCard(
                        section: topic.sections[index],
                        number: index + 1,
                        accentColor: category.accentColor,
                      ),
                      if (index < topic.sections.length - 1)
                        const SizedBox(height: AppSpacing.sm + 4),
                    ],
                  ],
                  if (topic.keyPoints.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    const AppSectionHeader(title: 'Key points'),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var index = 0; index < topic.keyPoints.length; index++) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: AppSizes.iconSm,
                                    color: category.accentColor,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    topic.keyPoints[index],
                                    style: textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                            if (index < topic.keyPoints.length - 1)
                              const SizedBox(height: AppSpacing.md),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (topic.reminder.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      color: category.accentColor.withValues(alpha: 0.10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            color: category.accentColor,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Remember this', style: textTheme.titleSmall),
                                const SizedBox(height: AppSpacing.xs),
                                Text(topic.reminder, style: textTheme.bodyMedium),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    key: const ValueKey('topic-complete-toggle'),
                    label: _completed ? 'Completed' : 'Mark as complete',
                    icon: _completed
                        ? Icons.check_circle_rounded
                        : Icons.check_circle_outline_rounded,
                    variant: _completed
                        ? AppButtonVariant.secondary
                        : AppButtonVariant.primary,
                    onPressed: _completionLoading ? null : _toggleCompletion,
                  ),
                  if (category.topics.length > 1) ...[
                    const SizedBox(height: AppSpacing.lg),
                    const AppSectionHeader(title: 'Continue reading'),
                    const SizedBox(height: AppSpacing.sm),
                    if (hasPrevious) ...[
                      AppButton(
                        key: const ValueKey('previous-topic'),
                        label: 'Previous: ${category.topics[topicIndex - 1].title}',
                        icon: Icons.arrow_back_rounded,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => _openTopic(context, topicIndex - 1),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (hasNext)
                      AppButton(
                        key: const ValueKey('next-topic'),
                        label: 'Next: ${category.topics[topicIndex + 1].title}',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () => _openTopic(context, topicIndex + 1),
                      ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Back to categories',
                    icon: Icons.grid_view_rounded,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({
    required this.section,
    required this.number,
    required this.accentColor,
  });

  final TopicSection section;
  final int number;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: textTheme.labelMedium?.copyWith(color: accentColor),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(section.heading, style: textTheme.titleMedium),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(section.explanation, style: textTheme.bodyLarge),
          if (section.example.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: accentColor.withValues(alpha: 0.22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: AppSizes.iconSm,
                        color: accentColor,
                      ),
                      const SizedBox(width: AppSpacing.xs + 2),
                      Flexible(
                        child: Text(
                          'Practical example',
                          style: textTheme.labelMedium?.copyWith(
                            color: accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  Text(
                    section.example,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs + 1,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs + 2),
          Flexible(
            child: Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
