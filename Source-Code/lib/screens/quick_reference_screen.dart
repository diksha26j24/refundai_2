import 'package:material_ui/material_ui.dart';

import '../models/quick_reference_card.dart';
import '../services/quick_reference_repository.dart';
import '../theme/app_spacing.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_section_header.dart';

class QuickReferenceScreen extends StatefulWidget {
  const QuickReferenceScreen({
    super.key,
    this.repository = const QuickReferenceRepository(),
  });

  final QuickReferenceRepository repository;

  @override
  State<QuickReferenceScreen> createState() => _QuickReferenceScreenState();
}

class _QuickReferenceScreenState extends State<QuickReferenceScreen> {
  late Future<List<QuickReferenceCard>> _cardsFuture;

  @override
  void initState() {
    super.initState();
    _cardsFuture = widget.repository.loadCards();
  }

  void _reload() {
    setState(() {
      _cardsFuture = widget.repository.loadCards();
    });
  }

  void _openCard(List<QuickReferenceCard> cards, int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuickReferenceDetailScreen(
          cards: cards,
          initialIndex: index,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Quick reference')),
      body: SafeArea(
        child: FutureBuilder<List<QuickReferenceCard>>(
          future: _cardsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _ReferenceMessage(
                icon: Icons.error_outline_rounded,
                title: 'Could not load reference cards',
                message: 'The offline quick reference could not be read.',
                actionLabel: 'Try again',
                actionKey: const ValueKey('quick-reference-retry-button'),
                onAction: _reload,
              );
            }

            final cards = snapshot.data ?? const <QuickReferenceCard>[];
            if (cards.isEmpty) {
              return _ReferenceMessage(
                icon: Icons.bolt_outlined,
                title: 'No reference cards yet',
                message:
                    'Offline refund awareness reference cards will appear here when content is available.',
                actionLabel: 'Reload cards',
                actionKey: const ValueKey('quick-reference-reload-button'),
                onAction: _reload,
              );
            }

            return ListView(
              padding: AppSpacing.screenPadding,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Refund awareness quick reference',
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Short, practical reminders you can check offline whenever a refund problem comes up.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppSectionHeader(
                          title: 'Reference cards',
                          subtitle:
                              '${cards.length} offline cards with quick explanations',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (var index = 0; index < cards.length; index++) ...[
                          _ReferenceCardTile(
                            card: cards[index],
                            onTap: () => _openCard(cards, index),
                          ),
                          if (index < cards.length - 1)
                            const SizedBox(height: AppSpacing.sm + 4),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class QuickReferenceDetailScreen extends StatefulWidget {
  const QuickReferenceDetailScreen({
    super.key,
    required this.cards,
    required this.initialIndex,
  });

  final List<QuickReferenceCard> cards;
  final int initialIndex;

  @override
  State<QuickReferenceDetailScreen> createState() =>
      _QuickReferenceDetailScreenState();
}

class _QuickReferenceDetailScreenState
    extends State<QuickReferenceDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  late int _index;

  @override
  void initState() {
    super.initState();
    final maxIndex = widget.cards.isEmpty ? 0 : widget.cards.length - 1;
    _index = widget.initialIndex < 0
        ? 0
        : widget.initialIndex > maxIndex
            ? maxIndex
            : widget.initialIndex;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _goPrevious() {
    if (_index == 0) {
      return;
    }
    setState(() {
      _index--;
    });
    _scrollToTop();
  }

  void _goNext() {
    if (_index >= widget.cards.length - 1) {
      return;
    }
    setState(() {
      _index++;
    });
    _scrollToTop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (widget.cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quick reference')),
        body: const Center(child: Text('No reference cards available.')),
      );
    }

    final card = widget.cards[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('Quick reference')),
      body: SafeArea(
        child: ListView(
          controller: _scrollController,
          padding: AppSpacing.screenPadding,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Card ${_index + 1} of ${widget.cards.length}',
                            key: const ValueKey('reference-detail-progress'),
                            style: textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          'Offline',
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        key: const ValueKey('reference-detail-progress-bar'),
                        value: (_index + 1) / widget.cards.length,
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      key: const ValueKey('reference-detail-card'),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: card.accentColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            child: Icon(
                              card.icon,
                              size: AppSizes.iconLg + 8,
                              color: card.accentColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'QUICK REFERENCE',
                            style: textTheme.labelSmall?.copyWith(
                              color: card.accentColor,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            card.title,
                            key: const ValueKey('reference-detail-title'),
                            style: textTheme.headlineSmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            card.explanation,
                            key: const ValueKey('reference-detail-explanation'),
                            style: textTheme.bodyLarge,
                          ),
                          if (card.remember.isNotEmpty) ...[
                            const Divider(height: AppSpacing.lg),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.push_pin_rounded,
                                  size: AppSizes.iconSm + 2,
                                  color: card.accentColor,
                                ),
                                const SizedBox(width: AppSpacing.sm + 4),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Remember',
                                        style: textTheme.labelMedium?.copyWith(
                                          color: card.accentColor,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xxs),
                                      Text(
                                        card.remember,
                                        key: const ValueKey(
                                          'reference-detail-remember',
                                        ),
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            key: const ValueKey('reference-previous-button'),
                            label: 'Previous',
                            icon: Icons.arrow_back_rounded,
                            variant: AppButtonVariant.secondary,
                            onPressed: _index == 0 ? null : _goPrevious,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm + 4),
                        Expanded(
                          child: AppButton(
                            key: const ValueKey('reference-next-button'),
                            label: 'Next',
                            icon: Icons.arrow_forward_rounded,
                            onPressed: _index >= widget.cards.length - 1
                                ? null
                                : _goNext,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Center(
                      child: AppButton(
                        key: const ValueKey('reference-all-cards-button'),
                        label: 'Back to all cards',
                        icon: Icons.grid_view_rounded,
                        variant: AppButtonVariant.text,
                        expanded: false,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferenceCardTile extends StatelessWidget {
  const _ReferenceCardTile({required this.card, required this.onTap});

  final QuickReferenceCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      key: ValueKey('reference-card-${card.id}'),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: card.accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              card.icon,
              size: AppSizes.iconMd,
              color: card.accentColor,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(card.title, style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  card.explanation,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Open card',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: AppSizes.iconSm,
                      color: colors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceMessage extends StatelessWidget {
  const _ReferenceMessage({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.actionKey,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final Key actionKey;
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
                Icon(
                  icon,
                  size: AppSizes.iconLg + 8,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge,
                ),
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
                  key: actionKey,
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
