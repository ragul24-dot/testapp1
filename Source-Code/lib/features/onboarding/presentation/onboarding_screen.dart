import 'package:material_ui/material_ui.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../domain/onboarding_step.dart';
import 'widgets/onboarding_slide.dart';

/// Short mobile-first onboarding experience introducing Findora's four core flows.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<OnboardingStep> _steps = [
    OnboardingStep(
      stepLabel: '1 · Report Lost Items',
      title: 'Report lost items fast',
      description:
          'Post missing keys, pets, wallets, or electronics with a local landmark so neighbours nearby can keep an eye out.',
      icon: Icons.search_outlined,
      tone: OnboardingTone.lost,
      highlights: [
        'Pick a category and last-seen street or park',
        'Highlight distinguishing details clearly',
      ],
    ),
    OnboardingStep(
      stepLabel: '2 · Report Found Items',
      title: 'Share what you found',
      description:
          'Spotted something left behind? Publish a found report in seconds so the rightful owner can recognize and claim it.',
      icon: Icons.volunteer_activism_outlined,
      tone: OnboardingTone.found,
      highlights: [
        'Mark where the item was found or dropped off',
        'Keep sensitive details private for ownership checks',
      ],
    ),
    OnboardingStep(
      stepLabel: '3 · Connect with Residents',
      title: 'Connect with neighbours',
      description:
          'Coordinate safely with trusted residents inside your neighbourhood circle and arrange handovers in public spots.',
      icon: Icons.forum_outlined,
      tone: OnboardingTone.community,
      highlights: [
        'Stay connected within your 1 km trusted radius',
        'Built-in safety tips for every handover',
      ],
    ),
    OnboardingStep(
      stepLabel: '4 · Track Updates',
      title: 'Track live updates',
      description:
          'Follow posts to see replies, match alerts, and reunited confirmations across your block in one place.',
      icon: Icons.notifications_active_outlined,
      tone: OnboardingTone.updates,
      highlights: [
        'Monitor open Lost, Found, and Reunited statuses',
        'Get notified when neighbours respond',
      ],
    ),
  ];

  bool get _isFirstPage => _currentPage == 0;
  bool get _isLastPage => _currentPage == _steps.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: AppBreakpoints.formMaxWidth,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.sm,
                  bottom: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    const Expanded(child: FindoraWordmark()),
                    if (!_isLastPage)
                      TextButton(
                        onPressed: widget.onFinished,
                        child: Text(
                          'Skip',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _steps.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    return OnboardingSlide(step: _steps[index]);
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                label: 'Step ${_currentPage + 1} of ${_steps.length}',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_steps.length, (index) {
                    final active = index == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? theme.colorScheme.primary
                            : colors.borderSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  children: [
                    if (!_isFirstPage) ...[
                      Expanded(
                        child: FindoraButton(
                          label: 'Back',
                          variant: FindoraButtonVariant.secondary,
                          fullWidth: true,
                          onPressed: _goToPreviousPage,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Expanded(
                      flex: _isFirstPage ? 1 : 2,
                      child: FindoraButton(
                        label: _isLastPage ? 'Get Started' : 'Next',
                        icon: _isLastPage
                            ? Icons.arrow_forward_outlined
                            : null,
                        fullWidth: true,
                        onPressed: _isLastPage
                            ? widget.onFinished
                            : _goToNextPage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _goToNextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _goToPreviousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }
}
