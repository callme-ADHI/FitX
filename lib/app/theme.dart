import 'package:flutter/material.dart';

/// FitX color palette:
/// Jet Black (#0A0A0A) + Crimson/Deep Red primary (#B33030 / #8B1E1E) +
/// Dark Amber secondary & alerts (#B8860B / #8C6508).
/// Red is the primary hero accent; amber is the secondary & alert/warning accent.
class FitxColors {
  FitxColors._();

  // Core surfaces
  static const Color background = Color(0xFF0A0A0A);
  static const Color surface = Color(0xFF161616);
  static const Color surfaceVariant = Color(0xFF1F1F1F);
  static const Color surfaceElevated = surfaceVariant;

  static const Color border = Color(0xFF282828);
  static const Color borderSubtle = Color(0xFF1E1E1E);

  // Typography
  static const Color textPrimary = Color(0xFFEDEDE8);
  static const Color textSecondary = Color(0xFF9A9A94);
  static const Color textMuted = Color(0xFF6B6B66);

  // Signature accents (Red primary + Amber secondary/alerts + Muted desaturated green)
  static const Color primary = Color(0xFFB33030);
  static const Color primaryVariant = Color(0xFF8B1E1E);
  static const Color secondary = Color(0xFFB8860B);
  static const Color secondaryVariant = Color(0xFF8C6508);
  static const Color danger = secondary;
  static const Color dangerVariant = secondary;
  static const Color success = Color(0xFF4A7856);

  // Semantic aliases mapped strictly to the restrained palette
  static const Color accent = primary;
  static const Color accentSlate = textSecondary;
  static const Color positive = success;
  static const Color warning = secondary;
  static const Color bonus = textSecondary;
}

class FitxTheme {
  FitxTheme._();

  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: FitxColors.primary,
      onPrimary: FitxColors.textPrimary,
      secondary: FitxColors.secondary,
      onSecondary: FitxColors.background,
      surface: FitxColors.surface,
      onSurface: FitxColors.textPrimary,
      surfaceContainerHighest: FitxColors.surfaceVariant,
      error: FitxColors.danger,
      onError: FitxColors.background,
      outline: FitxColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FitxColors.background,
      canvasColor: FitxColors.background,
      dividerColor: FitxColors.borderSubtle,
      splashColor: FitxColors.surfaceVariant.withValues(alpha: 0.45),
      highlightColor: Colors.transparent,
      appBarTheme: const AppBarTheme(
        backgroundColor: FitxColors.background,
        foregroundColor: FitxColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: FitxColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: FitxColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: FitxColors.border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: FitxColors.surface,
        indicatorColor: FitxColors.primary.withValues(alpha: 0.18),
        elevation: 0,
        height: 66,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? FitxColors.primary : FitxColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 21,
            color: selected ? FitxColors.primary : FitxColors.textSecondary,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FitxColors.surfaceVariant,
        labelStyle: const TextStyle(color: FitxColors.textSecondary, fontSize: 13),
        hintStyle: const TextStyle(color: FitxColors.textMuted, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: FitxColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: FitxColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: FitxColors.primary, width: 1.3),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FitxColors.primary,
          foregroundColor: FitxColors.textPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FitxColors.textPrimary,
          side: const BorderSide(color: FitxColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: FitxColors.primary,
        foregroundColor: FitxColors.textPrimary,
        elevation: 2,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: FitxColors.primary,
        inactiveTrackColor: FitxColors.border,
        thumbColor: FitxColors.primary,
        overlayColor: FitxColors.primary.withValues(alpha: 0.14),
        trackHeight: 2.5,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return FitxColors.textPrimary;
          return FitxColors.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return FitxColors.primary;
          return FitxColors.surfaceVariant;
        }),
        trackOutlineColor: WidgetStateProperty.all(FitxColors.border),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: FitxColors.textPrimary,
          fontSize: 26,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
        ),
        titleLarge: TextStyle(
          color: FitxColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
        titleMedium: TextStyle(
          color: FitxColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        bodyMedium: TextStyle(
          color: FitxColors.textPrimary,
          fontSize: 14,
          height: 1.4,
        ),
        bodySmall: TextStyle(
          color: FitxColors.textSecondary,
          fontSize: 12.5,
          height: 1.35,
        ),
        labelSmall: TextStyle(
          color: FitxColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
