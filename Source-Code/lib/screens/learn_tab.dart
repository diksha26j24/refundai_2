import 'package:material_ui/material_ui.dart';

import '../models/refund_category.dart';
import '../services/content_repository.dart';
import '../services/content_search.dart';
import '../theme/app_spacing.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_section_header.dart';
import '../widgets/app_text_field.dart';
import 'topic_detail_screen.dart';

class LearnTab extends StatefulWidget {
  const LearnTab({super.key});

  @override
  State<LearnTab> createState() => _LearnTabState();
}

class _LearnTabState extends State<LearnTab> {
  final ContentRepository _repository = const ContentRepository();
  final TextEditingController _searchController = TextEditingController();
  late Future<List<RefundCategory>> _categoriesFuture;
  String? _selectedCategoryId;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _repository.loadCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _categoriesFuture = _repository.loadCategories();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<List<RefundCategory>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _ContentMessage(
            icon: Icons.error_outline_rounded,
            title: 'Could not load local content',
            message: 'The offline refund awareness content could not be read.',
            actionLabel: 'Try again',
            onAction: _reload,
          );
        }

        final categories = snapshot.data ?? const <RefundCategory>[];
        if (categories.isEmpty) {
          return _ContentMessage(
            icon: Icons.category_outlined,
            title: 'No categories yet',
            message: 'Local refund categories will appear here when content is available.',
            actionLabel: 'Reload content',
            onAction: _reload,
          );
        }

        final selectedCategory = categories.firstWhere(
          (category) => category.id == _selectedCategoryId,
          orElse: () => categories.first,
        );
        final trimmedQuery = _query.trim();
        final hasQuery = trimmedQuery.isNotEmpty;
        final results = hasQuery
            ? ContentSearch.search(categories, trimmedQuery)
            : const <RefundSearchResult>[];

        return ListView(
          padding: AppSpacing.screenPadding,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Refund awareness', style: textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Search or choose a category to open an offline topic. All content is stored locally on your device.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      key: const ValueKey('learn-search-field'),
                      controller: _searchController,
                      hint: 'Search refund topics, tips, and scams',
                      prefixIcon: Icons.search_rounded,
                      suffixIcon: hasQuery
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: _clearSearch,
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                      textInputAction: TextInputAction.search,
                      onChanged: (value) {
                        setState(() {
                          _query = value;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (hasQuery) ...[
                      if (results.isEmpty)
                        _NoSearchResults(
                          query: trimmedQuery,
                          onClear: _clearSearch,
                        )
                      else ...[
                        AppSectionHeader(
                          title: 'Search results',
                          subtitle: '${results.length} matching topics for "$trimmedQuery"',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (var index = 0; index < results.length; index++) ...[
                          _SearchResultCard(result: results[index]),
                          if (index < results.length - 1)
                            const SizedBox(height: AppSpacing.sm + 4),
                        ],
                      ],
                    ] else ...[
                      AppSectionHeader(
                        title: 'Categories',
                        subtitle: '${categories.length} categories with offline topics',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 560 ? 4 : 2;
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: categories.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              crossAxisSpacing: AppSpacing.sm + 2,
                              mainAxisSpacing: AppSpacing.sm + 2,
                              mainAxisExtent: 148,
                            ),
                            itemBuilder: (context, index) {
                              final category = categories[index];
                              return _CategoryCard(
                                category: category,
                                selected: category.id == selectedCategory.id,
                                onTap: () {
                                  setState(() {
                                    _selectedCategoryId = category.id;
                                  });
                                },
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppSectionHeader(
                        title: selectedCategory.title,
                        subtitle: selectedCategory.description,
                        trailing: Text(
                          '${selectedCategory.topics.length} topics',
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (var index = 0; index < selectedCategory.topics.length; index++) ...[
                        _TopicCard(
                          category: selectedCategory,
                          topic: selectedCategory.topics[index],
                          topicIndex: index,
                        ),
                        if (index < selectedCategory.topics.length - 1)
                          const SizedBox(height: AppSpacing.sm + 4),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final RefundCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      key: ValueKey('category-${category.id}'),
      color: selected ? colors.primaryContainer : colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(
          color: selected
              ? colors.primary
              : colors.outlineVariant.withValues(alpha: 0.6),
          width: selected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm + 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: category.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      category.icon,
                      size: AppSizes.iconMd,
                      color: category.accentColor,
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: AppSizes.iconSm,
                      color: colors.primary,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: Text(
                  category.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    color: selected ? colors.onPrimaryContainer : colors.onSurface,
                  ),
                ),
              ),
              Text(
                '${category.topics.length} topics',
                style: textTheme.labelSmall?.copyWith(
                  color: selected
                      ? colors.onPrimaryContainer.withValues(alpha: 0.78)
                      : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.category,
    required this.topic,
    required this.topicIndex,
  });

  final RefundCategory category;
  final RefundTopic topic;
  final int topicIndex;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      key: ValueKey('topic-${topic.id}'),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TopicDetailScreen(
              category: category,
              topicIndex: topicIndex,
            ),
          ),
        );
      },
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
                Text(topic.title, style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  topic.summary,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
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
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Icon(
              Icons.chevron_right_rounded,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.result});

  final RefundSearchResult result;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final category = result.category;
    final topic = result.topic;

    return AppCard(
      key: ValueKey('search-result-${topic.id}'),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TopicDetailScreen(
              category: category,
              topicIndex: result.topicIndex,
            ),
          ),
        );
      },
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
          const SizedBox(width: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Icon(
              Icons.chevron_right_rounded,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoSearchResults extends StatelessWidget {
  const _NoSearchResults({
    required this.query,
    required this.onClear,
  });

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      key: const ValueKey('no-search-results'),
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
              Icons.search_off_rounded,
              size: AppSizes.iconLg + 4,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No matching topics',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Nothing in the offline library matched "$query". Try a shorter word or clear the search.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            key: const ValueKey('clear-search-button'),
            label: 'Clear search',
            icon: Icons.close_rounded,
            variant: AppButtonVariant.secondary,
            expanded: false,
            onPressed: onClear,
          ),
        ],
      ),
    );
  }
}

class _ContentMessage extends StatelessWidget {
  const _ContentMessage({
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
