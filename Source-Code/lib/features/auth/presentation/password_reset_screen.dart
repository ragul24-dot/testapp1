import 'package:material_ui/material_ui.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../application/auth_controller.dart';
import 'validators/auth_validators.dart';
import 'widgets/auth_error_banner.dart';

/// Mobile-first password reset screen with email validation and confirmation state.
class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _sentToEmail;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.authController,
          builder: (context, _) {
            final auth = widget.authController;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: ResponsiveContainer(
                maxWidth: AppBreakpoints.formMaxWidth,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: _sentToEmail != null
                        ? _ResetSentView(
                            email: _sentToEmail!,
                            onBackToLogin: () => Navigator.of(context).pop(),
                          )
                        : Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color: colors.trustTint,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                  ),
                                  child: Icon(
                                    Icons.lock_reset_outlined,
                                    color: theme.colorScheme.primary,
                                    size: AppSizes.iconLg,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'Forgot your password?',
                                  style: theme.textTheme.headlineSmall,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  'Enter the email linked to your Findora account and we will send password reset instructions.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                                if (auth.errorMessage != null) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  AuthErrorBanner(
                                    message: auth.errorMessage!,
                                    onDismiss: auth.clearError,
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.md),
                                FindoraTextField(
                                  label: 'Email address',
                                  controller: _emailController,
                                  hintText: 'neighbour@findora.app',
                                  prefixIcon: Icons.mail_outline,
                                  keyboardType: TextInputType.emailAddress,
                                  autofillHints: const [AutofillHints.email],
                                  textInputAction: TextInputAction.done,
                                  validator: AuthValidators.validateEmail,
                                  onChanged: (_) => auth.clearError(),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                FindoraButton(
                                  label: 'Send Reset Instructions',
                                  icon: Icons.mark_email_read_outlined,
                                  fullWidth: true,
                                  isLoading: auth.isLoading,
                                  onPressed: _submitReset,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                FindoraButton(
                                  label: 'Back to Sign in',
                                  variant: FindoraButtonVariant.ghost,
                                  fullWidth: true,
                                  onPressed: () {
                                    auth.clearError();
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _submitReset() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final email = _emailController.text.trim();
    final sent = await widget.authController.sendPasswordReset(email: email);
    if (sent && mounted) {
      setState(() => _sentToEmail = email);
    }
  }
}

class _ResetSentView extends StatelessWidget {
  const _ResetSentView({
    required this.email,
    required this.onBackToLogin,
  });

  final String email;
  final VoidCallback onBackToLogin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: colors.foundContainer,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(
            Icons.mark_email_read_outlined,
            color: colors.found,
            size: AppSizes.iconLg,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Check your inbox', style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Password reset instructions have been sent to $email.',
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        FindoraButton(
          label: 'Return to Sign in',
          icon: Icons.arrow_back_outlined,
          fullWidth: true,
          onPressed: onBackToLogin,
        ),
      ],
    );
  }
}
