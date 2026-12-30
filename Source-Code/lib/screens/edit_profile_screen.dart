import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../services/local_store.dart';
import '../theme/app_spacing.dart';
import '../utils/user_display.dart';
import '../utils/validators.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.user,
    required this.sessionEmail,
  });

  final AppUser? user;
  final String? sessionEmail;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final savedName = widget.user?.name.trim() ?? '';
    final savedEmail = widget.user?.email.trim() ?? '';
    _nameController = TextEditingController(
      text: savedName.isNotEmpty
          ? savedName
          : displayNameFor(widget.user, widget.sessionEmail),
    );
    _emailController = TextEditingController(
      text: savedEmail.isNotEmpty
          ? savedEmail
          : (widget.sessionEmail ?? '').trim(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);
    final currentEmail = widget.user?.email.trim().isNotEmpty == true
        ? widget.user!.email.trim()
        : (widget.sessionEmail ?? '').trim();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final updated = await LocalStore.updateUserProfile(
      currentEmail: currentEmail,
      name: name,
      email: email,
    );

    if (!mounted) {
      return;
    }
    if (!updated) {
      setState(() {
        _isSaving = false;
        _errorMessage = 'An account with this email already exists.';
      });
      return;
    }

    final savedUser = await LocalStore.findUserByEmail(email);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(
      savedUser ??
          AppUser(
            name: name,
            email: email,
            passwordHash: widget.user?.passwordHash ?? '',
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Profile details', style: textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Update the name and email stored on this device.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        key: const ValueKey('profile-name-field'),
                        controller: _nameController,
                        label: 'Full name',
                        hint: 'Enter your name',
                        prefixIcon: Icons.person_outline,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: Validators.name,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        key: const ValueKey('profile-email-field'),
                        controller: _emailController,
                        label: 'Email',
                        hint: 'name@example.com',
                        helperText: 'This is also your local login email.',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _save(),
                        validator: Validators.email,
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: colors.errorContainer,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: AppSizes.iconSm,
                                color: colors.onErrorContainer,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Your demo password stays the same when you edit these details.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        key: const ValueKey('save-profile-button'),
                        label: 'Save changes',
                        icon: Icons.check_rounded,
                        isLoading: _isSaving,
                        onPressed: _save,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        key: const ValueKey('cancel-profile-button'),
                        label: 'Cancel',
                        variant: AppButtonVariant.secondary,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
