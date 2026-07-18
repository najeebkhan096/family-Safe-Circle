import 'package:flutter/material.dart';

/// Spacing scale (4-pt base). Screen edge = sp20, sections = sp24.
abstract final class Sp {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
}

/// Radius scale (continuous corners).
abstract final class Rd {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
}

/// Motion tokens.
abstract final class HaloMotion {
  static const instant = Duration(milliseconds: 90);
  static const fast = Duration(milliseconds: 160);
  static const base = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 360);
  static const xslow = Duration(milliseconds: 600);
  static const easeOutQuint = Cubic(0.22, 1, 0.36, 1);
  static const easeOutBack = Cubic(0.34, 1.4, 0.64, 1);
}

/// Halo semantic tokens beyond ColorScheme, provided as a ThemeExtension.
class HaloTokens extends ThemeExtension<HaloTokens> {
  const HaloTokens({
    required this.bg,
    required this.bg2,
    required this.card,
    required this.raised,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.border,
    required this.primary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.teal,
    required this.tealContainer,
    required this.violet,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.error,
    required this.errorContainer,
    required this.mapTint,
    required this.mapRoad,
    required this.glassSurface,
  });

  final Color bg;
  final Color bg2;
  final Color card;
  final Color raised;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color border;
  final Color primary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color teal;
  final Color tealContainer;
  final Color violet;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color error;
  final Color errorContainer;
  final Color mapTint;
  final Color mapRoad;
  final Color glassSurface;

  LinearGradient get aurora => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: primary.computeLuminance() > 0.4
        ? const [Color(0xFF6E72FF), Color(0xFF35D8F0)]
        : const [Color(0xFF5A5FF0), Color(0xFF22C8E5)],
  );

  static const sunset = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8A5C), Color(0xFFFF5C7A)],
  );

  List<BoxShadow> get e1 => [
    BoxShadow(
      color: const Color(0xFF171A2E).withValues(alpha: .06),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
    BoxShadow(
      color: const Color(0xFF171A2E).withValues(alpha: .06),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  List<BoxShadow> get e2 => [
    BoxShadow(
      color: const Color(0xFF171A2E).withValues(alpha: .08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: const Color(0xFF5A5FF0).withValues(alpha: .10),
      blurRadius: 32,
      offset: const Offset(0, 12),
    ),
  ];

  List<BoxShadow> get glow => [
    BoxShadow(
      color: primary.withValues(alpha: .30),
      blurRadius: 24,
      offset: const Offset(0, 6),
    ),
  ];

  static const light = HaloTokens(
    bg: Color(0xFFF6F7FB),
    bg2: Color(0xFFEEF0FA),
    card: Color(0xFFFFFFFF),
    raised: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF171A2E),
    textSecondary: Color(0xFF5A5F73),
    textTertiary: Color(0xFF9296A8),
    border: Color(0xFFE7E9F2),
    primary: Color(0xFF5A5FF0),
    primaryContainer: Color(0xFFE4E5FF),
    onPrimaryContainer: Color(0xFF2A2D9E),
    teal: Color(0xFF0FA396),
    tealContainer: Color(0xFFD3F6F2),
    violet: Color(0xFF8B5CF6),
    success: Color(0xFF1DA860),
    successContainer: Color(0xFFDDF5E6),
    warning: Color(0xFFE8930C),
    warningContainer: Color(0xFFFBEBD0),
    error: Color(0xFFE5484D),
    errorContainer: Color(0xFFFCDDDE),
    mapTint: Color(0xFFE4E8F4),
    mapRoad: Color(0xFFFFFFFF),
    glassSurface: Color(0xC7FFFFFF),
  );

  static const dark = HaloTokens(
    bg: Color(0xFF0B0E1A),
    bg2: Color(0xFF141A33),
    card: Color(0xFF161B2E),
    raised: Color(0xFF1D2340),
    textPrimary: Color(0xFFF2F3F8),
    textSecondary: Color(0xFF9BA0B5),
    textTertiary: Color(0xFF63687E),
    border: Color(0xFF262D47),
    primary: Color(0xFF8B8FFF),
    primaryContainer: Color(0xFF2E3170),
    onPrimaryContainer: Color(0xFFDCDDFF),
    teal: Color(0xFF3DD6C6),
    tealContainer: Color(0xFF0F4A44),
    violet: Color(0xFFB79BFF),
    success: Color(0xFF4ADE80),
    successContainer: Color(0xFF123B26),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF3D2E0A),
    error: Color(0xFFFF6369),
    errorContainer: Color(0xFF46141B),
    mapTint: Color(0xFF101630),
    mapRoad: Color(0xFF2A3152),
    glassSurface: Color(0xB8161B2E),
  );

  @override
  HaloTokens copyWith() => this;

  @override
  HaloTokens lerp(HaloTokens? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return HaloTokens(
      bg: c(bg, other.bg),
      bg2: c(bg2, other.bg2),
      card: c(card, other.card),
      raised: c(raised, other.raised),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textTertiary: c(textTertiary, other.textTertiary),
      border: c(border, other.border),
      primary: c(primary, other.primary),
      primaryContainer: c(primaryContainer, other.primaryContainer),
      onPrimaryContainer: c(onPrimaryContainer, other.onPrimaryContainer),
      teal: c(teal, other.teal),
      tealContainer: c(tealContainer, other.tealContainer),
      violet: c(violet, other.violet),
      success: c(success, other.success),
      successContainer: c(successContainer, other.successContainer),
      warning: c(warning, other.warning),
      warningContainer: c(warningContainer, other.warningContainer),
      error: c(error, other.error),
      errorContainer: c(errorContainer, other.errorContainer),
      mapTint: c(mapTint, other.mapTint),
      mapRoad: c(mapRoad, other.mapRoad),
      glassSurface: c(glassSurface, other.glassSurface),
    );
  }
}

extension HaloContext on BuildContext {
  HaloTokens get halo => Theme.of(this).extension<HaloTokens>()!;
}
