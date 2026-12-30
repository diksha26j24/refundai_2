import 'package:material_ui/material_ui.dart';

import '../models/refund_category.dart';
import '../services/content_repository.dart';
import '../services/local_store.dart';
import '../theme/app_spacing.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_section_header.dart';
import 'topic_detail_screen.dart';

class SavedTab extends StatefulWidget {
  const SavedTab({super.key, required this.onOpenLearn});

  final VoidCallback onOpenLearn;

  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> {
  final ContentRepository _repository = const ContentRepository();
  List<RefundCategory> _categories = const [];
  List<String> _bookmarkedIds = const [];
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  Future<void> _loadContent() async {
    try {
      final categories = await _repository.loadCategories();
      final ids = await LocalStore.getBookmarkedTopicIds();
      if (!mounted) {
        return;
      }
      setState(() {
        _categories = categories;
        _bookmarkedIds = ids;
        _loading = false;
        _hasError = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _hasError = false;
    });
    await _loadContent();
  }

  Future<void> _refreshBookmarks() async {
    final ids = await LocalStore.getBookmarkedTopicIds();
    if (!mounted) {
      return;
    }
    setState(() {
      _bookmarkedIds = ids;
    });
  }

  Future<void> _removeBookmark(String topicId) async {
    await LocalStore.removeBookmark(topicId);
    if (!mounted) {
      return;
    }
    setState(() {
      _bookmarkedIds = _bookmarkedIds.where((id) => id != topicId).toList();
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Bookmark removed')));
  }

  Future<void> _openTopic(RefundCategory category, int topicIndex) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TopicDetailScreen(
          category: category,
          topicIndex: topicIndex,
        ),
      ),
    );
    if (!mounted) {
      return;
    }
    await _refreshBookmarks();
  }

  List<_SavedEntry> get _entries {
    final entries = <_SavedEntry>[];
    for (final id in _bookmarkedIds) {
      for (final category in _categories) {
        final index = category.topics.indexWhere((topic) => topic.id == id);
        if (index != -1) {
          entries.add(
            _SavedEntry(
              category: category,
              topic: category.topics[index],
              topicIndex: index,
            ),
          );
          break;
        }
      }
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hasError) {
      return _SavedMessage(
        icon: Icons.error_outline_rounded,
        title: 'Could not load saved topics',
        message: 'Your offline bookmarks could not be read right now.',
        actionLabel: 'Try again',
        onAction: _reload,
      );
    }

    final entries = _entries;

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Saved topics', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Bookmarked refund topics stay on this device for offline reading.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (entries.isEmpty)
                  _EmptyBookmarks(onBrowse: widget.onOpenLearn)
                else ...[
                  AppSectionHeader(
                    title: 'Your bookmarks',
                    subtitle:
                        '${entries.length} saved ${entries.length == 1 ? 'topic' : 'topics'}',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (var index = 0; index < entries.length; index++) ...[
                    _SavedTopicCard(
                      entry: entries[index],
                      onOpen: () => _openTopic(
                        entries[index].category,
                        entries[index].topicIndex,
                      ),
                      onRemove: () => _removeBookmark(entries[index].topic.id),
                    ),
                    if (index < entries.length - 1)
                      const SizedBox(height: AppSpacing.sm + 4),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SavedEntry {
  const _SavedEntry({
    required this.category,
    required this.topic,
    required this.topicIndex,
  });

  final RefundCategory category;
  final RefundTopic topic;
  final int topicIndex;
}

class _SavedTopicCard extends StatelessWidget {
  const _SavedTopicCard({
    required this.entry,
    required this.onOpen,
    required this.onRemove,
  });

  final _SavedEntry entry;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final category = entry.category;
    final topic = entry.topic;

    return AppCard(
      key: ValueKey('saved-topic-${topic.id}'),
      onTap: onOpen,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: category.accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              category.icon,
              size: AppSizes.iconMd,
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
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(topic.title, style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  topic.summary,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            '${topic.readMinutes} min read',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.offline_bolt_rounded,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            'Offline',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            key: ValueKey('remove-bookmark-${topic.id}'),
            tooltip: 'Remove bookmark',
            onPressed: onRemove,
            icon: Icon(Icons.bookmark_rounded, color: colors.primary),
          ),
        ],
      ),
    );
  }
}

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      key: const ValueKey('empty-bookmarks'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.bookmark_border_rounded,
              size: AppSizes.iconLg + 4,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No bookmarked topics yet',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Open any refund topic and tap the bookmark icon to save it here for offline reading.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            key: const ValueKey('browse-topics-button'),
            label: 'Browse topics',
            icon: Icons.menu_book_rounded,
            expanded: false,
            onPressed: onBrowse,
          ),
        ],
      ),
    );
  }
}

class _SavedMessage extends StatelessWidget {
  const _SavedMessage({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: AppSizes.iconLg + 8, color: colors.onSurfaceVariant),
                const SizedBox(height: AppSpacing.md),
                Text(title, textAlign: TextAlign.center, style: textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: actionLabel,
                  onPressed: onAction,
                  expanded: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
