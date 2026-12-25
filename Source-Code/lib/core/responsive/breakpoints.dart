import 'package:flutter/widgets.dart';

import '../theme/app_spacing.dart';

/// Material 3 mobile-first viewport size classes.
enum ScreenSize { compact, medium, expanded }

/// Responsive layout breakpoints and adaptive metrics.
abstract final class AppBreakpoints {
  static const double compactMax = 600;
  static const double mediumMax = 840;
  static const double maxContentWidth = 960;
  static const double formMaxWidth = 560;

  static ScreenSize fromWidth(double width) {
    if (width < compactMax) return ScreenSize.compact;
    if (width < mediumMax) return ScreenSize.medium;
    return ScreenSize.expanded;
  }

  static ScreenSize of(BuildContext context) {
    return fromWidth(MediaQuery.sizeOf(context).width);
  }

  static bool isCompact(BuildContext context) =>
      of(context) == ScreenSize.compact;

  static bool isMedium(BuildContext context) =>
      of(context) == ScreenSize.medium;

  static bool isExpanded(BuildContext context) =>
      of(context) == ScreenSize.expanded;

  static bool useTwoColumnDetail(double width) => width >= mediumMax;

  static int gridColumns(double width) {
    if (width < compactMax) return 1;
    if (width < mediumMax) return 2;
    return 3;
  }

  static double horizontalPadding(double width) {
    if (width < compactMax) return AppSpacing.md;
    if (width < mediumMax) return AppSpacing.lg;
    return AppSpacing.xl;
  }
}
