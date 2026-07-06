import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design direction: "code editor at night" — this app teaches programming,
/// so the visual identity borrows from the tool its learners already live
/// in (dark editor chrome, monospace headings, terminal-window framing)
/// instead of a generic Material blue theme.
///
/// Single source of truth for styling — change values here to restyle the
/// whole app. Every screen uses Theme.of(context) rather than hardcoded
/// colors, so edits here propagate everywhere.
class AppTheme {
  // ---- Brand tokens ----
  static const Color bg = Color(0xFF0F1115);
  static const Color surface = Color(0xFF171A21);
  static const Color surfaceRaised = Color(0xFF1E222B);
  static const Color accent = Color(0xFF5EEAD4);
  static const Color accentDim = Color(0xFF2DD4BF);
  static const Color warn = Color(0xFFF5A623);
  static const Color danger = Color(0xFFEF6F6C);
  static const Color textPrimary = Color(0xFFE7E9EE);
  static const Color textMuted = Color(0xFF9AA3B2);
  static const Color onAccent = Color(0xFF06201C);
  static const double cardRadius = 14;
  static const double buttonRadius = 12;

  /// Monospace for headings — signature "dev tool" look.
  static TextStyle displayFont({
    double fontSize = 20,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: weight,
      color: color ?? textPrimary,
      letterSpacing: -0.3,
      height: 1.25,
    );
  }

  /// Sans-serif for buttons, labels, and UI chrome — clearer at small sizes.
  static TextStyle uiFont({
    double fontSize = 15,
    FontWeight weight = FontWeight.w600,
    Color? color,
    double letterSpacing = 0.2,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: weight,
      color: color ?? textPrimary,
      letterSpacing: letterSpacing,
      height: 1.3,
    );
  }

  static TextStyle get buttonLabel => uiFont(
        fontSize: 15,
        weight: FontWeight.w600,
        color: onAccent,
        letterSpacing: 0.25,
      );

  static TextStyle get outlinedButtonLabel => uiFont(
        fontSize: 14,
        weight: FontWeight.w600,
        color: accent,
        letterSpacing: 0.2,
      );

  static RoundedRectangleBorder get buttonShape => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(buttonRadius),
      );

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    final inter = GoogleFonts.interTextTheme(base.textTheme);

    final textTheme = inter.apply(
      bodyColor: textPrimary,
      displayColor: textPrimary,
    ).copyWith(
      headlineSmall: displayFont(fontSize: 22),
      titleLarge: displayFont(fontSize: 20),
      titleMedium: displayFont(fontSize: 16, weight: FontWeight.w600),
      titleSmall: displayFont(fontSize: 14, weight: FontWeight.w500),
      bodyLarge: inter.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: inter.bodyMedium?.copyWith(fontSize: 15, height: 1.45),
      bodySmall: inter.bodySmall?.copyWith(fontSize: 13, height: 1.4, color: textMuted),
      labelLarge: uiFont(fontSize: 15, weight: FontWeight.w600),
      labelMedium: uiFont(fontSize: 13, weight: FontWeight.w500, color: textMuted),
      labelSmall: uiFont(fontSize: 11, weight: FontWeight.w500, color: textMuted),
    );

    final filledStyle = FilledButton.styleFrom(
      backgroundColor: accent,
      foregroundColor: onAccent,
      disabledBackgroundColor: accent.withValues(alpha: 0.35),
      disabledForegroundColor: onAccent.withValues(alpha: 0.5),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      textStyle: buttonLabel,
      shape: buttonShape,
      elevation: 0,
    );

    final outlinedStyle = OutlinedButton.styleFrom(
      foregroundColor: accent,
      disabledForegroundColor: textMuted,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      textStyle: outlinedButtonLabel,
      shape: buttonShape,
      side: BorderSide(color: accent.withValues(alpha: 0.45)),
    );

    final textBtnStyle = TextButton.styleFrom(
      foregroundColor: accent,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      textStyle: outlinedButtonLabel.copyWith(fontWeight: FontWeight.w500),
      shape: buttonShape,
    );

    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: base.colorScheme.copyWith(
        surface: surface,
        primary: accent,
        secondary: warn,
        error: danger,
        onSurface: textPrimary,
        onSurfaceVariant: textMuted,
        primaryContainer: surfaceRaised,
        secondaryContainer: surfaceRaised,
        errorContainer: const Color(0xFF3A2323),
        surfaceContainerLow: surface,
        surfaceContainerHighest: surfaceRaised,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: displayFont(fontSize: 18),
        toolbarTextStyle: uiFont(fontSize: 16, weight: FontWeight.w500),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: Color(0xFF262B36), width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(style: filledStyle),
      elevatedButtonTheme: ElevatedButtonThemeData(style: filledStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: outlinedStyle),
      textButtonTheme: TextButtonThemeData(style: textBtnStyle),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: onAccent,
        elevation: 2,
        extendedTextStyle: buttonLabel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return uiFont(
              fontSize: 13,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? onAccent : textPrimary,
            );
          }),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: accent.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return uiFont(
            fontSize: 12,
            weight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? accent : textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? accent : textMuted,
            size: 24,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceRaised,
        contentTextStyle: uiFont(fontSize: 14, weight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Color(0xFF262B36)),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceRaised,
        labelStyle: uiFont(fontSize: 14, weight: FontWeight.w500, color: textMuted),
        hintStyle: uiFont(fontSize: 14, weight: FontWeight.w400, color: textMuted),
        floatingLabelStyle: uiFont(fontSize: 13, weight: FontWeight.w500, color: accent),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2E3440), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2E3440), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: Color(0xFF262B36),
      ),
      dividerColor: const Color(0xFF262B36),
      listTileTheme: ListTileThemeData(
        titleTextStyle: uiFont(fontSize: 15, weight: FontWeight.w600),
        subtitleTextStyle: uiFont(fontSize: 13, weight: FontWeight.w400, color: textMuted),
      ),
    );
  }

  /// Light theme kept as a fallback for users who prefer it — same accent
  /// language, just inverted surfaces.
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: accentDim,
        secondary: warn,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: false,
        titleTextStyle: displayFont(fontSize: 18, color: const Color(0xFF11151C)),
      ),
    );
  }
}
