import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../models/quiz_result_record.dart';
import '../models/refund_category.dart';
import '../services/app_settings.dart';
import '../services/content_repository.dart';
import '../services/local_store.dart';
import '../theme/app_spacing.dart';
import '../utils/user_display.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_section_header.dart';
import 'app_info_screen.dart';
import 'edit_profile_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({
    super.key,
    required this.user,
    required this.sessionEmail,
    required this.onLogout,
    this.onProfileUpdated,
  });

  final AppUser? user;
  final String? sessionEmail;
  final VoidCallback onLogout;
  final VoidCallback? onProfileUpdated;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  static const ContentRepository _contentRepository = ContentRepository();

  bool _loading = true;
  String? _error;
  int _totalTopics = 0;
  List<RefundTopic> _completedTopics = [];
  List<QuizResultRecord> _quizHistory = [];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    if (!_loading || _error != null) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final categories = await _contentRepository.loadCategories();
      final completedIds = await LocalStore.getCompletedTopicIds();
      final history = await LocalStore.getQuizHistory();
      final completedSet = completedIds.toSet();
      final seenIds = <String>{};
      final completedTopics = <RefundTopic>[];
      var totalTopics = 0;

      for (final category in categories) {
        for (final topic in category.topics) {
          if (topic.id.trim().isEmpty) {
            continue;
          }
          totalTopics++;
          if (completedSet.contains(topic.id) && seenIds.add(topic.id)) {
            completedTopics.add(topic);
          }
        }
      }

      if (!mounted) {
        return;
      }
      setState(() {
        _totalTopics = totalTopics;
        _completedTopics = completedTopics;
        _quizHistory = history;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = 'Could not load your learning progress.';
        _loading = false;
      });
    }
  }

  Future<void> _openEditProfile() async {
    final updated = await Navigator.of(context).push<AppUser>(
      MaterialPageRoute<AppUser>(
        builder: (_) => EditProfileScreen(
          user: widget.user,
          sessionEmail: widget.sessionEmail,
        ),
      ),
    );
    if (updated == null || !mounted) {
      return;
    }
    widget.onProfileUpdated?.call();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Profile updated')));
  }

  void _openAppInfo() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const AppInfoScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final settings = AppSettingsScope.of(context);
    final user = widget.user;
    final sessionEmail = widget.sessionEmail;
    final name = user?.name.trim().isNotEmpty == true
        ? user!.name.trim()
        : displayNameFor(user, sessionEmail);
    final email = (user?.email.trim().isNotEmpty == true)
        ? user!.email.trim()
        : (sessionEmail ?? 'No email available');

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
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: colors.primaryContainer,
                        child: Text(
                          profileInitialFor(user, sessionEmail),
                          style: textTheme.headlineSmall?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleLarge,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  key: const ValueKey('edit-profile-button'),
                  label: 'Edit profile',
                  icon: Icons.edit_outlined,
                  variant: AppButtonVariant.secondary,
                  onPressed: _openEditProfile,
                ),
                const SizedBox(height: AppSpacing.lg),
                const AppSectionHeader(
                  title: 'Account summary',
                  subtitle: 'Everything here stays on this device',
                ),
                const SizedBox(height: AppSpacing.sm),
                const AppCard(
                  child: Column(
                    children: [
                      _ProfileInfoRow(
                        icon: Icons.offline_bolt_rounded,
                        title: 'Offline-first',
                        subtitle: 'Guides and your demo account work without internet.',
                      ),
                      Divider(),
                      _ProfileInfoRow(
                        icon: Icons.lock_outline_rounded,
                        title: 'Local demo account',
                        subtitle: 'Your session is stored locally for this learning demo.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const AppSectionHeader(
                  title: 'Learning progress',
                  subtitle: 'Your place is saved on this device',
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildProgress(context),
                const SizedBox(height: AppSpacing.lg),
                const AppSectionHeader(
                  title: 'Theme',
                  subtitle: 'Choose how Refundia looks on this device',
                ),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  key: const ValueKey('theme-settings-card'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Appearance', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Follow your device or pick a light or dark theme.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          key: const ValueKey('theme-mode-selector'),
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('System'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) {
                            if (selection.isNotEmpty) {
                              settings.setThemeMode(selection.first);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const AppSectionHeader(
                  title: 'Preferences',
                  subtitle: 'Saved locally for this app',
                ),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  key: const ValueKey('preferences-card'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Text size', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Make reading lessons and questions easier.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<AppTextSize>(
                          key: const ValueKey('text-size-selector'),
                          segments: const [
                            ButtonSegment(
                              value: AppTextSize.standard,
                              label: Text('Standard'),
                            ),
                            ButtonSegment(
                              value: AppTextSize.large,
                              label: Text('Large'),
                            ),
                          ],
                          selected: {settings.textSize},
                          onSelectionChanged: (selection) {
                            if (selection.isNotEmpty) {
                              settings.setTextSize(selection.first);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Divider(),
                      SwitchListTile(
                        key: const ValueKey('confirm-logout-switch'),
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Confirm before logout'),
                        subtitle: const Text(
                          'Ask for confirmation before clearing your local session.',
                        ),
                        value: settings.confirmLogout,
                        onChanged: settings.setConfirmLogout,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const AppSectionHeader(
                  title: 'Application',
                  subtitle: 'About Refundia and your on-device data',
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  key: const ValueKey('app-info-button'),
                  label: 'Application information',
                  icon: Icons.info_outline_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: _openAppInfo,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Logout',
                  icon: Icons.logout_rounded,
                  variant: AppButtonVariant.danger,
                  onPressed: widget.onLogout,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Demo authentication is for learning only. Do not reuse a real password.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgress(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (_loading) {
      return const AppCard(
        key: ValueKey('learning-progress-loading'),
        child: Row(
          children: [
            SizedBox(
              width: AppSizes.iconSm,
              height: AppSizes.iconSm,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(child: Text('Loading progress...')),
          ],
        ),
      );
    }

    if (_error != null) {
      return AppCard(
        key: const ValueKey('learning-progress-error'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_error!, style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Your saved progress is safe. Try loading it again.',
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Try again',
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.secondary,
              expanded: false,
              onPressed: _loadProgress,
            ),
          ],
        ),
      );
    }

    final completedCount = _completedTopics.length;
    final progress = _totalTopics > 0 ? completedCount / _totalTopics : 0.0;
    final percentage = (progress * 100).round();
    final bestPercentage = _quizHistory.isEmpty
        ? 0
        : _quizHistory
              .map((result) => result.percentage)
              .reduce((best, value) => value > best ? value : best);
    final latest = _quizHistory.isEmpty ? null : _quizHistory.first;
    final progressMessage = completedCount == 0
        ? 'Start a topic in Learn to see your progress grow.'
        : completedCount >= _totalTopics
        ? 'All topics completed. Great work!'
        : 'Keep going — pick another topic from Learn.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          key: const ValueKey('learning-progress-overview'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Topics completed',
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '$completedCount of $_totalTopics',
                key: const ValueKey('completed-topics-text'),
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  key: const ValueKey('topic-progress-bar'),
                  value: progress,
                  minHeight: 10,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '$percentage% complete',
                    key: const ValueKey('topic-progress-percentage'),
                    style: textTheme.labelLarge,
                  ),
                  Text(
                    '$completedCount / $_totalTopics topics',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                progressMessage,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const AppSectionHeader(
          title: 'Completed topics',
          subtitle: 'Marked complete from topic details',
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          key: const ValueKey('completed-topics-list'),
          child: _completedTopics.isEmpty
              ? const _EmptyProgressRow(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'No completed topics yet',
                  subtitle:
                      'Open a topic and mark it complete to track it here.',
                )
              : Column(
                  children: [
                    for (
                      var index = 0;
                      index < _completedTopics.length;
                      index++
                    ) ...[
                      if (index > 0) const Divider(),
                      _CompletedTopicRow(
                        key: ValueKey(
                          'completed-topic-${_completedTopics[index].id}',
                        ),
                        title: _completedTopics[index].title,
                      ),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const AppSectionHeader(
          title: 'Quiz history',
          subtitle: 'Your offline quiz attempts and scores',
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          key: const ValueKey('quiz-history'),
          child: _quizHistory.isEmpty
              ? const _EmptyProgressRow(
                  icon: Icons.quiz_outlined,
                  title: 'No quiz attempts yet',
                  subtitle: 'Finish the quiz to save your first score.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _QuizStat(
                            key: const ValueKey('quiz-history-attempts'),
                            label: 'Attempts',
                            value: '${_quizHistory.length}',
                          ),
                        ),
                        Expanded(
                          child: _QuizStat(
                            key: const ValueKey('quiz-history-best'),
                            label: 'Best score',
                            value: '$bestPercentage%',
                          ),
                        ),
                        Expanded(
                          child: _QuizStat(
                            key: const ValueKey('quiz-history-latest'),
                            label: 'Latest score',
                            value: '${latest!.score}/${latest.total}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(),
                    for (
                      var index = 0;
                      index < _quizHistory.length;
                      index++
                    ) ...[
                      if (index > 0) const Divider(),
                      _QuizHistoryRow(
                        key: ValueKey('quiz-history-item-$index'),
                        attemptNumber: _quizHistory.length - index,
                        result: _quizHistory[index],
                        index: index,
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _QuizStat extends StatelessWidget {
  const _QuizStat({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(value, style: textTheme.titleMedium),
      ],
    );
  }
}

class _CompletedTopicRow extends StatelessWidget {
  const _CompletedTopicRow({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: AppSizes.iconSm,
            color: colors.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(title, style: textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _QuizHistoryRow extends StatelessWidget {
  const _QuizHistoryRow({
    super.key,
    required this.attemptNumber,
    required this.result,
    required this.index,
  });

  final int attemptNumber;
  final QuizResultRecord result;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              Icons.quiz_rounded,
              size: AppSizes.iconSm,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Attempt $attemptNumber', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${result.score} / ${result.total} correct',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  _formatCompletedAt(result.completedAt),
                  key: ValueKey('quiz-history-date-$index'),
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${result.percentage}%',
            key: ValueKey('quiz-history-percentage-$index'),
            style: textTheme.titleMedium?.copyWith(color: colors.primary),
          ),
        ],
      ),
    );
  }
}

class _EmptyProgressRow extends StatelessWidget {
  const _EmptyProgressRow({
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSizes.iconMd, color: colors.onSurfaceVariant),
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
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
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
            size: AppSizes.iconSm,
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

String _formatCompletedAt(DateTime dateTime) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final local = dateTime.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour >= 12 ? 'PM' : 'AM';
  return '${months[local.month - 1]} ${local.day}, ${local.year} • '
      '$hour:$minute $period';
}
