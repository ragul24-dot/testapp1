import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

enum FindoraButtonVariant { primary, secondary, tonal, ghost }

/// Reusable mobile-first button enforcing >=48dp touch targets and loading states.
class FindoraButton extends StatelessWidget {
  const FindoraButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = FindoraButtonVariant.primary,
    this.isLoading = false,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final FindoraButtonVariant variant;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          const SizedBox(
            width: AppSizes.iconSm,
            height: AppSizes.iconSm,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: AppSpacing.xs),
        ] else if (icon != null) ...[
          Icon(icon, size: AppSizes.iconSm),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    final Widget button = switch (variant) {
      FindoraButtonVariant.primary => FilledButton(
          onPressed: effectiveOnPressed,
          child: content,
        ),
      FindoraButtonVariant.secondary => OutlinedButton(
          onPressed: effectiveOnPressed,
          child: content,
        ),
      FindoraButtonVariant.tonal => FilledButton.tonal(
          onPressed: effectiveOnPressed,
          child: content,
        ),
      FindoraButtonVariant.ghost => TextButton(
          onPressed: effectiveOnPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppSizes.minTouchTarget),
          ),
          child: content,
        ),
    };

    if (!fullWidth) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
