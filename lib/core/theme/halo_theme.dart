import 'package:flutter/material.dart';
import 'halo_tokens.dart';

abstract final class HaloTheme {
  static ThemeData light() => _build(HaloTokens.light, Brightness.light);
  static ThemeData dark() => _build(HaloTokens.dark, Brightness.dark);

  static ThemeData _build(HaloTokens t, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF5A5FF0),
          brightness: brightness,
        ).copyWith(
          primary: t.primary,
          primaryContainer: t.primaryContainer,
          onPrimaryContainer: t.onPrimaryContainer,
          secondary: t.teal,
          tertiary: t.violet,
          error: t.error,
          surface: t.bg,
          surfaceContainerLowest: t.card,
          outline: t.border,
        );

    final text = _textTheme(t);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: t.bg,
      splashFactory: InkSparkle.splashFactory,
      textTheme: text,
      extensions: [t],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        iconTheme: IconThemeData(color: t.textPrimary, size: 24),
      ),
      cardTheme: CardThemeData(
        color: t.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Rd.lg),
        ),
      ),
      dividerTheme: DividerThemeData(color: t.border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.card,
        hintStyle: TextStyle(color: t.textTertiary, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Sp.s16,
          vertical: Sp.s16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Rd.sm),
          borderSide: BorderSide(color: t.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Rd.sm),
          borderSide: BorderSide(color: t.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Rd.sm),
          borderSide: BorderSide(color: t.primary, width: 1.5),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? t.primary : t.border,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light
            ? const Color(0xFF171A2E)
            : const Color(0xFFF2F3F8),
        contentTextStyle: TextStyle(
          color: brightness == Brightness.light
              ? Colors.white
              : const Color(0xFF171A2E),
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Rd.md),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.xl)),
        ),
        showDragHandle: true,
        dragHandleColor: t.textTertiary.withValues(alpha: .4),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Rd.xl),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium!.copyWith(color: t.textSecondary),
      ),
    );
  }

  static TextTheme _textTheme(HaloTokens t) {
    final p = t.textPrimary;
    return TextTheme(
      // display-lg 40/46 -1.0
      displayLarge: TextStyle(
        fontSize: 40,
        height: 46 / 40,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
        color: p,
      ),
      // display-sm 32/38 -0.5
      displaySmall: TextStyle(
        fontSize: 32,
        height: 38 / 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -.5,
        color: p,
      ),
      // headline 24/30
      headlineMedium: TextStyle(
        fontSize: 24,
        height: 30 / 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -.25,
        color: p,
      ),
      // title-lg 20/26
      titleLarge: TextStyle(
        fontSize: 20,
        height: 26 / 20,
        fontWeight: FontWeight.w600,
        color: p,
      ),
      // title-md 17/22
      titleMedium: TextStyle(
        fontSize: 17,
        height: 22 / 17,
        fontWeight: FontWeight.w600,
        color: p,
      ),
      // title-sm 15/20
      titleSmall: TextStyle(
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w600,
        color: p,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 24 / 16, color: p),
      bodyMedium: TextStyle(fontSize: 14, height: 20 / 14, color: p),
      bodySmall: TextStyle(
        fontSize: 12.5,
        height: 17 / 12.5,
        color: t.textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 16,
        height: 20 / 16,
        fontWeight: FontWeight.w600,
        letterSpacing: .1,
        color: p,
      ),
      labelMedium: TextStyle(
        fontSize: 13,
        height: 16 / 13,
        fontWeight: FontWeight.w600,
        letterSpacing: .2,
        color: p,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w600,
        letterSpacing: .4,
        color: t.textSecondary,
      ),
    );
  }
}
