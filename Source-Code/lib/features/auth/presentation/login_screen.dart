import 'package:material_ui/material_ui.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../application/auth_controller.dart';
import 'validators/auth_validators.dart';
import 'widgets/auth_error_banner.dart';
import 'widgets/google_sign_in_button.dart';

/// Mobile-first email and optional Google sign-in screen for Findora.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.authController,
          builder: (context, _) {
            final auth = widget.authController;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: ResponsiveContainer(
                  maxWidth: AppBreakpoints.formMaxWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: FindoraWordmark(showTagline: true)),
                      const SizedBox(height: AppSpacing.lg),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome back, neighbour',
                                  style: theme.textTheme.headlineSmall,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  'Sign in to post lost or found reports and receive nearby alerts.',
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
                                  textInputAction: TextInputAction.next,
                                  validator: AuthValidators.validateEmail,
                                  onChanged: (_) => auth.clearError(),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                FindoraTextField(
                                  label: 'Password',
                                  controller: _passwordController,
                                  hintText: 'Enter your password',
                                  prefixIcon: Icons.lock_outline,
                                  obscureText: _obscurePassword,
                                  autofillHints: const [AutofillHints.password],
                                  textInputAction: TextInputAction.done,
                                  validator:
                                      AuthValidators.validateLoginPassword,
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
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: auth.isLoading
                                        ? null
                                        : () {
                                            auth.clearError();
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.forgotPassword,
                                            );
                                          },
                                    child: const Text('Forgot password?'),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                FindoraButton(
                                  label: 'Sign in',
                                  icon: Icons.login_outlined,
                                  fullWidth: true,
                                  isLoading: auth.isLoading,
                                  onPressed: _submitLogin,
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
                                  label: 'Continue with Google',
                                  isLoading: auth.isLoading,
                                  onPressed: _handleGoogleSignIn,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'New to Findora?',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                          TextButton(
                            onPressed: auth.isLoading
                                ? null
                                : () {
                                    auth.clearError();
                                    Navigator.of(context).pushNamed(
                                      AppRoutes.signup,
                                    );
                                  },
                            child: const Text('Create an account'),
                          ),
                        ],
                      ),
                      Center(
                        child: TextButton(
                          onPressed: auth.isLoading
                              ? null
                              : () {
                                  auth.continueAsGuest();
                                },
                          child: Text(
                            'Browse nearby board as guest',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _submitLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await widget.authController.signInWithEmail(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  Future<void> _handleGoogleSignIn() async {
    await widget.authController.signInWithGoogle();
  }
}
