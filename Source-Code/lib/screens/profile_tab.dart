import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../theme/app_spacing.dart';
import '../utils/user_display.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_section_header.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.user,
    required this.sessionEmail,
    required this.onLogout,
  });

  final AppUser? user;
  final String? sessionEmail;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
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
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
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
                AppButton(
                  label: 'Logout',
                  icon: Icons.logout_rounded,
                  variant: AppButtonVariant.danger,
                  onPressed: onLogout,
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
