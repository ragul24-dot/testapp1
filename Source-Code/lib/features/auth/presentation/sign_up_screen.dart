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
import 'widgets/google_sign_in_button.dart';

/// Mobile-first neighbour sign-up screen supporting email and optional Google sign-in.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _neighbourhoodController = TextEditingController(text: 'Maple Grove');
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _neighbourhoodController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.authController,
          builder: (context, _) {
            final auth = widget.authController;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: ResponsiveContainer(
                maxWidth: AppBreakpoints.formMaxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Join your neighbourhood',
                                style: theme.textTheme.headlineSmall,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                'Create a trusted Findora profile to report items and coordinate safe returns.',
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
                                label: 'Full name',
                                controller: _nameController,
                                hintText: 'e.g. Priya Sharma',
                                prefixIcon: Icons.person_outline,
                                autofillHints: const [AutofillHints.name],
                                textInputAction: TextInputAction.next,
                                validator: AuthValidators.validateName,
                                onChanged: (_) => auth.clearError(),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              FindoraTextField(
                                label: 'Email address',
                                controller: _emailController,
                                hintText: 'priya@example.com',
                                prefixIcon: Icons.mail_outline,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                textInputAction: TextInputAction.next,
                                validator: AuthValidators.validateEmail,
                                onChanged: (_) => auth.clearError(),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              FindoraTextField(
                                label: 'Neighbourhood',
                                controller: _neighbourhoodController,
                                hintText: 'e.g. Maple Grove',
                                prefixIcon: Icons.home_work_outlined,
                                textInputAction: TextInputAction.next,
                                validator: AuthValidators.validateNeighbourhood,
                                onChanged: (_) => auth.clearError(),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              FindoraTextField(
                                label: 'Password',
                                controller: _passwordController,
                                hintText: 'At least 8 characters',
                                helperText:
                                    'Use 8+ characters with at least one letter and one number.',
                                prefixIcon: Icons.lock_outline,
                                obscureText: _obscurePassword,
                                autofillHints: const [AutofillHints.newPassword],
                                textInputAction: TextInputAction.next,
                                validator: AuthValidators.validateNewPassword,
                                onChanged: (_) => auth.clearError(),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              FindoraTextField(
                                label: 'Confirm password',
                                controller: _confirmPasswordController,
                                hintText: 'Re-enter your password',
                                prefixIcon: Icons.lock_reset_outlined,
                                obscureText: _obscureConfirm,
                                textInputAction: TextInputAction.done,
                                validator: (value) =>
                                    AuthValidators.validateConfirmPassword(
                                  value,
                                  _passwordController.text,
                                ),
                                onChanged: (_) => auth.clearError(),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _obscureConfirm = !_obscureConfirm;
                                    });
                                  },
                                  tooltip: _obscureConfirm
                                      ? 'Show confirm password'
                                      : 'Hide confirm password',
                                  icon: Icon(
                                    _obscureConfirm
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              FindoraButton(
                                label: 'Create Findora Account',
                                icon: Icons.person_add_alt_1_outlined,
                                fullWidth: true,
                                isLoading: auth.isLoading,
                                onPressed: _submitSignUp,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(color: colors.borderSubtle),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                    ),
                                    child: Text(
                                      'or',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: colors.textMuted),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(color: colors.borderSubtle),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              GoogleSignInButton(
                                label: 'Sign up with Google',
                                isLoading: auth.isLoading,
                                onPressed: _handleGoogleSignUp,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Already have an account?',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                        TextButton(
                          onPressed: auth.isLoading
                              ? null
                              : () {
                                  auth.clearError();
                                  Navigator.of(context).pop();
                                },
                          child: const Text('Sign in'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _submitSignUp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final success = await widget.authController.signUpWithEmail(
      fullName: _nameController.text,
      email: _emailController.text,
      neighbourhood: _neighbourhoodController.text,
      password: _passwordController.text,
    );
    if (success && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _handleGoogleSignUp() async {
    final success = await widget.authController.signInWithGoogle();
    if (success && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }
}
