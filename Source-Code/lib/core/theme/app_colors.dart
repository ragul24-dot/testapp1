import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Trustworthy, community-focused color tokens with WCAG AA contrast pairs
/// for Findora light and dark themes.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.lost,
    required this.onLost,
    required this.lostContainer,
    required this.found,
    required this.onFound,
    required this.foundContainer,
    required this.reunited,
    required this.onReunited,
    required this.reunitedContainer,
    required this.borderSubtle,
    required this.textMuted,
    required this.surfaceElevated,
    required this.trustTint,
    required this.focusRing,
  });

  // Friendly, trustworthy community palette
  // Light primary #0B6E64 on white/cream exceeds 5.8:1 WCAG AA contrast.
  static const Color brandPrimary = Color(0xFF0B6E64);
  static const Color brandPrimaryContainer = Color(0xFFD6F3EE);
  static const Color brandOnPrimaryContainer = Color(0xFF07403A);

  static const Color brandPrimaryDark = Color(0xFF5EEAD4);
  static const Color brandPrimaryContainerDark = Color(0xFF103F3A);
  static const Color brandOnPrimaryContainerDark = Color(0xFFCCFBF1);

  // Warm neighbourly amber-terracotta accent (#B94E22 on white >= 5.0:1).
  static const Color brandSecondary = Color(0xFFB94E22);
  static const Color brandSecondaryContainer = Color(0xFFFDE8DC);
  static const Color brandOnSecondaryContainer = Color(0xFF5C2109);

  static const Color brandSecondaryDark = Color(0xFFFDBA74);
  static const Color brandSecondaryContainerDark = Color(0xFF4A2511);
  static const Color brandOnSecondaryContainerDark = Color(0xFFFFEDD5);

  // Warm, approachable surfaces
  static const Color lightBackground = Color(0xFFF8F5EF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEFEAE0);

  static const Color darkBackground = Color(0xFF0F1413);
  static const Color darkSurface = Color(0xFF18201E);
  static const Color darkSurfaceVariant = Color(0xFF222C29);

  final Color lost;
  final Color onLost;
  final Color lostContainer;
  final Color found;
  final Color onFound;
  final Color foundContainer;
  final Color reunited;
  final Color onReunited;
  final Color reunitedContainer;
  final Color borderSubtle;
  final Color textMuted;
  final Color surfaceElevated;
  final Color trustTint;
  final Color focusRing;

  static const AppColors light = AppColors(
    lost: Color(0xFFB42318),
    onLost: Color(0xFFFFFFFF),
    lostContainer: Color(0xFFFEE4E2),
    found: Color(0xFF06684B),
    onFound: Color(0xFFFFFFFF),
    foundContainer: Color(0xFFD1FAE5),
    reunited: Color(0xFF1D4ED8),
    onReunited: Color(0xFFFFFFFF),
    reunitedContainer: Color(0xFFDBEAFE),
    borderSubtle: Color(0xFFE5DFD3),
    textMuted: Color(0xFF4E5B57),
    surfaceElevated: Color(0xFFFFFFFF),
    trustTint: Color(0xFFE7F6F3),
    focusRing: Color(0xFF004D43),
  );

  static const AppColors dark = AppColors(
    lost: Color(0xFFFCA5A5),
    onLost: Color(0xFF450A0A),
    lostContainer: Color(0xFF471818),
    found: Color(0xFF6EE7B7),
    onFound: Color(0xFF022C22),
    foundContainer: Color(0xFF0F382B),
    reunited: Color(0xFF93C5FD),
    onReunited: Color(0xFF0F172A),
    reunitedContainer: Color(0xFF152A4A),
    borderSubtle: Color(0xFF2B3633),
    textMuted: Color(0xFFB2C0BC),
    surfaceElevated: Color(0xFF1D2624),
    trustTint: Color(0xFF142E2A),
    focusRing: Color(0xFF99F6E4),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? light;
  }

  /// Computes WCAG 2.1 contrast ratio between [foreground] and [background].
  static double contrastRatio(Color foreground, Color background) {
    final l1 = _relativeLuminance(foreground);
    final l2 = _relativeLuminance(background);
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  static double _relativeLuminance(Color color) {
    double linearize(double channel) {
      return channel <= 0.03928
          ? channel / 12.92
          : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
    }

    final r = linearize(color.r);
    final g = linearize(color.g);
    final b = linearize(color.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  @override
  AppColors copyWith({
    Color? lost,
    Color? onLost,
    Color? lostContainer,
    Color? found,
    Color? onFound,
    Color? foundContainer,
    Color? reunited,
    Color? onReunited,
    Color? reunitedContainer,
    Color? borderSubtle,
    Color? textMuted,
    Color? surfaceElevated,
    Color? trustTint,
    Color? focusRing,
  }) {
    return AppColors(
      lost: lost ?? this.lost,
      onLost: onLost ?? this.onLost,
      lostContainer: lostContainer ?? this.lostContainer,
      found: found ?? this.found,
      onFound: onFound ?? this.onFound,
      foundContainer: foundContainer ?? this.foundContainer,
      reunited: reunited ?? this.reunited,
      onReunited: onReunited ?? this.onReunited,
      reunitedContainer: reunitedContainer ?? this.reunitedContainer,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      textMuted: textMuted ?? this.textMuted,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      trustTint: trustTint ?? this.trustTint,
      focusRing: focusRing ?? this.focusRing,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      lost: Color.lerp(lost, other.lost, t)!,
      onLost: Color.lerp(onLost, other.onLost, t)!,
      lostContainer: Color.lerp(lostContainer, other.lostContainer, t)!,
      found: Color.lerp(found, other.found, t)!,
      onFound: Color.lerp(onFound, other.onFound, t)!,
      foundContainer: Color.lerp(foundContainer, other.foundContainer, t)!,
      reunited: Color.lerp(reunited, other.reunited, t)!,
      onReunited: Color.lerp(onReunited, other.onReunited, t)!,
      reunitedContainer:
          Color.lerp(reunitedContainer, other.reunitedContainer, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      trustTint: Color.lerp(trustTint, other.trustTint, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
    );
  }
}
