import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../application/location_service.dart';
import '../../domain/neighbourhood_location.dart';

/// Interactive neighbourhood map supporting tap-to-place, draggable marker,
/// current-location snap, and privacy-zone radius visualization.
class InteractiveLocationMap extends StatelessWidget {
  const InteractiveLocationMap({
    super.key,
    required this.location,
    this.height = 220,
    this.interactive = true,
    this.onCoordinatesChanged,
    this.onCurrentLocationTap,
  });

  final NeighbourhoodLocation location;
  final double height;
  final bool interactive;
  final void Function(double latitude, double longitude)? onCoordinatesChanged;
  final VoidCallback? onCurrentLocationTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final markerOffset = _coordsToOffset(
          location.displayLatitude,
          location.displayLongitude,
          Size(width, height),
        );

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Container(
            height: height,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: colors.borderSubtle),
            ),
            child: Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: interactive
                      ? (details) => _emitFromOffset(
                            details.localPosition,
                            Size(width, height),
                          )
                      : null,
                  onPanUpdate: interactive
                      ? (details) => _emitFromOffset(
                            details.localPosition,
                            Size(width, height),
                          )
                      : null,
                  child: CustomPaint(
                    size: Size(width, height),
                    painter: _NeighbourhoodMapPainter(
                      isDark: isDark,
                      primaryColor: theme.colorScheme.primary,
                      secondaryColor: theme.colorScheme.secondary,
                      markerCenter: markerOffset,
                      showPrivacyRadius: location.isApproximate,
                    ),
                  ),
                ),
                // Draggable marker handle
                Positioned(
                  left: (markerOffset.dx - 20).clamp(0.0, width - 40),
                  top: (markerOffset.dy - 36).clamp(0.0, height - 40),
                  child: GestureDetector(
                    onPanUpdate: interactive
                        ? (details) {
                            final next = Offset(
                              markerOffset.dx + details.delta.dx,
                              markerOffset.dy + details.delta.dy,
                            );
                            _emitFromOffset(next, Size(width, height));
                          }
                        : null,
                    child: Semantics(
                      label: interactive
                          ? 'Draggable location marker'
                          : 'Reported location area',
                      child: SizedBox(
                        key: const Key('draggable-map-marker'),
                        width: 40,
                        height: 40,
                        child: Icon(
                          location.isApproximate
                              ? Icons.radio_button_checked
                              : Icons.location_on,
                          size: location.isApproximate ? 30 : 38,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ),
                  ),
                ),
                // Top-left privacy & coordinate indicator
                Positioned(
                  top: AppSpacing.xs,
                  left: AppSpacing.xs,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs + 1,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: colors.borderSubtle),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            location.privacyMode.icon,
                            size: 14,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Text(
                            location.isApproximate
                                ? '~250 m privacy zone'
                                : 'Exact landmark pin',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (interactive && onCurrentLocationTap != null)
                  Positioned(
                    right: AppSpacing.xs,
                    bottom: AppSpacing.xs,
                    child: FloatingActionButton.small(
                      heroTag: null,
                      tooltip: 'Use current location',
                      onPressed: onCurrentLocationTap,
                      child: const Icon(Icons.my_location),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Offset _coordsToOffset(double lat, double lng, Size size) {
    const latSpan = LocationService.maxLat - LocationService.minLat;
    const lngSpan = LocationService.maxLng - LocationService.minLng;
    final normX = ((lng - LocationService.minLng) / lngSpan).clamp(0.05, 0.95);
    final normY =
        (1.0 - ((lat - LocationService.minLat) / latSpan)).clamp(0.08, 0.92);
    return Offset(normX * size.width, normY * size.height);
  }

  void _emitFromOffset(Offset offset, Size size) {
    if (onCoordinatesChanged == null || size.width <= 0 || size.height <= 0) {
      return;
    }
    const latSpan = LocationService.maxLat - LocationService.minLat;
    const lngSpan = LocationService.maxLng - LocationService.minLng;
    final normX = (offset.dx / size.width).clamp(0.0, 1.0);
    final normY = (1.0 - (offset.dy / size.height)).clamp(0.0, 1.0);
    final lng = LocationService.minLng + normX * lngSpan;
    final lat = LocationService.minLat + normY * latSpan;
    onCoordinatesChanged!(lat, lng);
  }
}

class _NeighbourhoodMapPainter extends CustomPainter {
  const _NeighbourhoodMapPainter({
    required this.isDark,
    required this.primaryColor,
    required this.secondaryColor,
    required this.markerCenter,
    required this.showPrivacyRadius,
  });

  final bool isDark;
  final Color primaryColor;
  final Color secondaryColor;
  final Offset markerCenter;
  final bool showPrivacyRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = isDark ? const Color(0xFF15201E) : const Color(0xFFECEAE2);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Park green area
    final parkPaint = Paint()
      ..color = isDark ? const Color(0xFF1B342D) : const Color(0xFFD5EAD9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.14,
          size.height * 0.2,
          size.width * 0.34,
          size.height * 0.42,
        ),
        const Radius.circular(18),
      ),
      parkPaint,
    );

    // Secondary green square
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.64,
          size.height * 0.14,
          size.width * 0.24,
          size.height * 0.26,
        ),
        const Radius.circular(14),
      ),
      parkPaint,
    );

    // Neighbourhood roads grid
    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF2B3A36) : const Color(0xFFFFFFFF)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    for (final yFactor in [0.28, 0.55, 0.8]) {
      canvas.drawLine(
        Offset(0, size.height * yFactor),
        Offset(size.width, size.height * yFactor),
        roadPaint,
      );
    }

    for (final xFactor in [0.22, 0.5, 0.78]) {
      canvas.drawLine(
        Offset(size.width * xFactor, 0),
        Offset(size.width * xFactor, size.height),
        roadPaint,
      );
    }

    // Subtle secondary streets
    final minorRoad = Paint()
      ..color = isDark ? const Color(0xFF222E2B) : const Color(0xFFF6F4EE)
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(0, size.height * 0.42),
      Offset(size.width, size.height * 0.42),
      minorRoad,
    );
    canvas.drawLine(
      Offset(size.width * 0.36, 0),
      Offset(size.width * 0.36, size.height),
      minorRoad,
    );

    // Known landmark dots
    final landmarkDot = Paint()..color = primaryColor.withValues(alpha: 0.45);
    for (final pos in [
      Offset(size.width * 0.32, size.height * 0.38),
      Offset(size.width * 0.52, size.height * 0.28),
      Offset(size.width * 0.74, size.height * 0.56),
      Offset(size.width * 0.24, size.height * 0.76),
    ]) {
      canvas.drawCircle(pos, 4, landmarkDot);
    }

    // Privacy-friendly ~250m approximate zone circle
    if (showPrivacyRadius) {
      final zoneFill = Paint()
        ..color = primaryColor.withValues(alpha: 0.18)
        ..style = PaintingStyle.fill;
      final zoneStroke = Paint()
        ..color = primaryColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawCircle(markerCenter, 42, zoneFill);
      canvas.drawCircle(markerCenter, 42, zoneStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _NeighbourhoodMapPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.markerCenter != markerCenter ||
        oldDelegate.showPrivacyRadius != showPrivacyRadius;
  }
}
