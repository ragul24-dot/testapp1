import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Custom-drawn Findora community pin and beacon brand mark.
class FindoraMark extends StatelessWidget {
  const FindoraMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Findora logo',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: CustomPaint(
          painter: _FindoraMarkPainter(
            pinColor: scheme.primary,
            sparkColor: scheme.secondary,
            innerColor: scheme.surface,
          ),
        ),
      ),
    );
  }
}

class _FindoraMarkPainter extends CustomPainter {
  const _FindoraMarkPainter({
    required this.pinColor,
    required this.sparkColor,
    required this.innerColor,
  });

  final Color pinColor;
  final Color sparkColor;
  final Color innerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final pinPaint = Paint()
      ..color = pinColor
      ..style = PaintingStyle.fill;

    final center = Offset(w * 0.5, h * 0.43);
    final radius = w * 0.25;

    final pinPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..moveTo(center.dx - radius * 0.72, center.dy + radius * 0.55)
      ..quadraticBezierTo(
        center.dx,
        h * 0.88,
        center.dx,
        h * 0.83,
      )
      ..quadraticBezierTo(
        center.dx,
        h * 0.88,
        center.dx + radius * 0.72,
        center.dy + radius * 0.55,
      )
      ..close();

    canvas.drawPath(pinPath, pinPaint);

    // Inner beacon ring
    canvas.drawCircle(
      center,
      radius * 0.48,
      Paint()..color = innerColor,
    );

    // Warm community heart/spark center
    canvas.drawCircle(
      center,
      radius * 0.23,
      Paint()..color = sparkColor,
    );
  }

  @override
  bool shouldRepaint(covariant _FindoraMarkPainter oldDelegate) {
    return oldDelegate.pinColor != pinColor ||
        oldDelegate.sparkColor != sparkColor ||
        oldDelegate.innerColor != innerColor;
  }
}

/// Horizontal brand lockup combining [FindoraMark] with clean typography.
class FindoraWordmark extends StatelessWidget {
  const FindoraWordmark({
    super.key,
    this.showTagline = false,
  });

  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FindoraMark(size: 34),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Findora',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  letterSpacing: -0.3,
                ),
              ),
              if (showTagline)
                Text(
                  'Neighbourhood Lost & Found',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
