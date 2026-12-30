import 'package:material_ui/material_ui.dart';

import '../models/quiz_question.dart';
import '../services/quiz_repository.dart';
import '../services/quiz_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_section_header.dart';

class QuizTab extends StatefulWidget {
  const QuizTab({super.key});

  @override
  State<QuizTab> createState() => _QuizTabState();
}

class _QuizTabState extends State<QuizTab> {
  final QuizRepository _repository = const QuizRepository();
  final ScrollController _scrollController = ScrollController();
  List<QuizQuestion> _questions = const [];
  QuizSession? _session;
  bool _loading = true;
  bool _hasError = false;
  bool _showResult = false;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadQuiz() async {
    try {
      final questions = await _repository.loadQuestions();
      if (!mounted) {
        return;
      }
      setState(() {
        _questions = questions;
        _session = null;
        _showResult = false;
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
    await _loadQuiz();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _startQuiz() {
    if (_questions.isEmpty) {
      return;
    }
    setState(() {
      _session = QuizSession(_questions);
      _showResult = false;
    });
    _scrollToTop();
  }

  void _selectAnswer(int optionIndex) {
    final session = _session;
    if (session == null) {
      return;
    }
    setState(() {
      session.selectAnswer(optionIndex);
    });
  }

  void _goToQuestion(int index) {
    final session = _session;
    if (session == null) {
      return;
    }
    setState(() {
      session.goTo(index);
    });
    _scrollToTop();
  }

  void _goToPrevious() {
    final session = _session;
    if (session == null || session.isFirst) {
      return;
    }
    setState(() {
      session.goToPrevious();
    });
    _scrollToTop();
  }

  void _goToNextOrFinish() {
    final session = _session;
    if (session == null) {
      return;
    }
    if (!session.isLast) {
      setState(() {
        session.goToNext();
      });
      _scrollToTop();
      return;
    }
    if (!session.isComplete) {
      return;
    }
    setState(() {
      _showResult = true;
    });
    _scrollToTop();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hasError) {
      return _QuizMessage(
        icon: Icons.error_outline_rounded,
        title: 'Could not load the quiz',
        message: 'The offline quiz questions could not be read right now.',
        actionLabel: 'Try again',
        onAction: _reload,
      );
    }
    if (_questions.isEmpty) {
      return _QuizMessage(
        icon: Icons.quiz_outlined,
        title: 'No quiz questions yet',
        message: 'Offline quiz questions will appear here when content is available.',
        actionLabel: 'Reload quiz',
        onAction: _reload,
      );
    }

    final session = _session;
    if (session == null) {
      return _buildStart(context);
    }
    if (_showResult) {
      return _buildResult(context, session);
    }
    return _buildQuestion(context, session);
  }

  Widget _scrollBody(Widget child) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: AppSpacing.screenPadding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: child,
        ),
      ),
    );
  }

  Widget _buildStart(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final questionCount = _questions.length;
    final endColor = Color.lerp(colors.primary, colors.tertiary, 0.5) ?? colors.primary;

    return _scrollBody(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primary, endColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.22),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'OFFLINE QUIZ',
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.onPrimary.withValues(alpha: 0.82),
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Refund awareness quiz',
                        style: textTheme.headlineSmall?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Test your refund knowledge with quick multiple-choice questions.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onPrimary.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.onPrimary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Icon(
                    Icons.quiz_rounded,
                    size: AppSizes.iconLg + 8,
                    color: colors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSectionHeader(
            title: 'What to expect',
            subtitle: '$questionCount questions, all stored on this device',
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              children: [
                _StartInfoRow(
                  icon: Icons.format_list_numbered_rounded,
                  title: '$questionCount multiple-choice questions',
                  subtitle: 'Choose one answer for each question. You can change it any time before finishing.',
                ),
                const Divider(height: AppSpacing.lg),
                const _StartInfoRow(
                  icon: Icons.swap_horiz_rounded,
                  title: 'Move freely between questions',
                  subtitle: 'Use Previous, Next, or the question navigator to revisit any question.',
                ),
                const Divider(height: AppSpacing.lg),
                const _StartInfoRow(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'Score calculated on this device',
                  subtitle: 'Answer every question, then finish the quiz to see your score.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            key: const ValueKey('quiz-start-button'),
            label: 'Start quiz',
            icon: Icons.play_arrow_rounded,
            onPressed: _startQuiz,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.offline_bolt_rounded,
                size: 14,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'No internet connection needed.',
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(BuildContext context, QuizSession session) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final question = session.currentQuestion;
    final isLast = session.isLast;

    return _scrollBody(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Refund awareness quiz', style: textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Question ${session.currentIndex + 1} of ${session.totalQuestions}',
                      key: const ValueKey('quiz-question-progress'),
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '${session.answeredCount}/${session.totalQuestions} answered',
                  key: const ValueKey('quiz-answered-progress'),
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              key: const ValueKey('quiz-progress-bar'),
              value: session.questionProgress,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Question navigator', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Jump to any question. Filled numbers are answered.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (var index = 0; index < session.totalQuestions; index++)
                      _QuestionNavigatorButton(
                        index: index,
                        selected: index == session.currentIndex,
                        answered: session.isAnswered(index),
                        onTap: () => _goToQuestion(index),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'QUESTION ${session.currentIndex + 1}',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(question.prompt, style: textTheme.titleLarge),
                const SizedBox(height: AppSpacing.md),
                for (var index = 0; index < question.options.length; index++) ...[
                  _QuizOptionTile(
                    key: ValueKey('quiz-option-${question.id}-$index'),
                    letter: String.fromCharCode(65 + index),
                    text: question.options[index],
                    selected: session.currentSelection == index,
                    onTap: () => _selectAnswer(index),
                  ),
                  if (index < question.options.length - 1)
                    const SizedBox(height: AppSpacing.sm + 2),
                ],
              ],
            ),
          ),
          if (isLast) ...[
            const SizedBox(height: AppSpacing.md),
            _FinishHint(session: session),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  key: const ValueKey('quiz-previous-button'),
                  label: 'Previous',
                  icon: Icons.arrow_back_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: session.isFirst ? null : _goToPrevious,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: AppButton(
                  key: const ValueKey('quiz-next-button'),
                  label: isLast ? 'Finish quiz' : 'Next',
                  icon: isLast
                      ? Icons.check_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: isLast && !session.isComplete
                      ? null
                      : _goToNextOrFinish,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResult(BuildContext context, QuizSession session) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final result = session.calculateResult();

    late final String feedbackTitle;
    late final String feedbackMessage;
    if (result.percentage >= 80) {
      feedbackTitle = 'Excellent work!';
      feedbackMessage =
          'You have a strong understanding of refund safety. Keep using these habits.';
    } else if (result.percentage >= 50) {
      feedbackTitle = 'Good effort!';
      feedbackMessage =
          'You know the basics. Review the topics you missed and try again.';
    } else {
      feedbackTitle = 'Keep learning';
      feedbackMessage =
          'Revisit the refund guides in Learn, then retry the quiz to strengthen your knowledge.';
    }

    return _scrollBody(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.emoji_events_rounded,
                    size: AppSizes.iconLg + 8,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Quiz complete!',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '${result.score} / ${result.total}',
                  key: const ValueKey('quiz-result-score'),
                  textAlign: TextAlign.center,
                  style: textTheme.headlineLarge?.copyWith(
                    fontSize: 44,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${result.percentage}%',
                  key: const ValueKey('quiz-result-percentage'),
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    key: const ValueKey('quiz-result-progress'),
                    value: result.total == 0 ? 0 : result.score / result.total,
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  feedbackTitle,
                  key: const ValueKey('quiz-result-feedback'),
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  feedbackMessage,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${result.score}',
                        key: const ValueKey('quiz-result-correct'),
                        style: textTheme.titleLarge,
                      ),
                      Text(
                        'Correct',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Icon(Icons.close_rounded, color: colors.error),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${result.incorrect}',
                        key: const ValueKey('quiz-result-incorrect'),
                        style: textTheme.titleLarge,
                      ),
                      Text(
                        'Incorrect',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            key: const ValueKey('quiz-retry-button'),
            label: 'Retry quiz',
            icon: Icons.replay_rounded,
            onPressed: _startQuiz,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${result.answered} of ${result.total} questions answered',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _StartInfoRow extends StatelessWidget {
  const _StartInfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            icon,
            size: AppSizes.iconSm + 2,
            color: colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuestionNavigatorButton extends StatelessWidget {
  const _QuestionNavigatorButton({
    required this.index,
    required this.selected,
    required this.answered,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final bool answered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final background = selected
        ? colors.primary
        : answered
            ? colors.primaryContainer
            : colors.surface;
    final foreground = selected
        ? colors.onPrimary
        : answered
            ? colors.onPrimaryContainer
            : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Question ${index + 1}${answered ? ', answered' : ''}',
      child: Material(
        key: ValueKey('quiz-nav-${index + 1}'),
        color: background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: BorderSide(
            color: selected || answered
                ? colors.primary
                : colors.outlineVariant,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: Text(
                '${index + 1}',
                style: textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizOptionTile extends StatelessWidget {
  const _QuizOptionTile({
    super.key,
    required this.letter,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + 4,
              vertical: AppSpacing.sm + 4,
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.primary
                        : colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      letter,
                      style: textTheme.labelMedium?.copyWith(
                        color: selected
                            ? colors.onPrimary
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Text(
                    text,
                    style: textTheme.bodyMedium?.copyWith(
                      color: selected
                          ? colors.onPrimaryContainer
                          : colors.onSurface,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked,
                  size: AppSizes.iconMd,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FinishHint extends StatelessWidget {
  const _FinishHint({required this.session});

  final QuizSession session;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final complete = session.isComplete;
    final accent = complete ? colors.primary : AppColors.warning;
    final message = complete
        ? 'All questions answered. Ready to see your score.'
        : 'Answer all questions to finish. ${session.remainingCount} remaining.';

    return Container(
      key: ValueKey(complete ? 'quiz-ready-hint' : 'quiz-incomplete-hint'),
      padding: const EdgeInsets.all(AppSpacing.sm + 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            complete ? Icons.check_circle_rounded : Icons.info_outline_rounded,
            size: AppSizes.iconSm + 2,
            color: accent,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizMessage extends StatelessWidget {
  const _QuizMessage({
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
