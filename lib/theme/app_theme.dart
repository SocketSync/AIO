import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// FinWise brand color palette tokens.
///
/// Defines the Royal Navy primary (`#00236F`), Growth Emerald secondary
/// (`#006C49`), Material 3 surface container ramp (`#FAF8FF`–`#E3E1E9`),
/// neutral text/outline/border tokens, and semantic alert/error colors.
class AppColors {
  // Brand primary & emerald growth accent tokens
  static const Color primary = Color(0xFF00236F);
  static const Color primaryContainer = Color(0xFF1E3A8A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFF006C49);
  static const Color secondaryContainer = Color(0xFF6CF8BB);
  static const Color secondaryFixed = Color(0xFF6FFBBE);
  static const Color onSecondaryFixed = Color(0xFF002113);

  // Material 3 surface & container hierarchy
  static const Color surface = Color(0xFFFAF8FF);
  static const Color surfaceContainerLow = Color(0xFFF4F3FA);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainer = Color(0xFFEEEDF4);
  static const Color surfaceContainerHigh = Color(0xFFE9E7EF);
  static const Color surfaceContainerHighest = Color(0xFFE3E1E9);

  // Semantic accents, outlines, and typography contrast tokens
  static const Color growthMintSubtle = Color(0xFFD1FAE5);
  static const Color primaryFixedDim = Color(0xFFB6C4FF);
  static const Color outline = Color(0xFF757682);
  static const Color outlineVariant = Color(0xFFC5C5D3);
  static const Color alertCoral = Color(0xFFEF4444);
  static const Color alertCoralSubtle = Color(0xFFFEE2E2);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color onSurface = Color(0xFF1A1B21);
  static const Color onSurfaceVariant = Color(0xFF444651);
  static const Color borderNeutral = Color(0xFFE2E8F0);
  static const Color error = Color(0xFFBA1A1A);
}

/// Material 3 theme configuration for the FinWise application.
///
/// Centralizes reusable control styling and color/typography choices for screens.
class AppTheme {
  /// Default border radius shared across FinWise text inputs (AIO-66).
  static const double inputBorderRadius = 12.0;

  /// Unified layout width and design tokens matching the Web Portal CSS variables.
  static const double maxContentWidth = 640.0;
  static const double pageHorizontalPadding = 16.0;
  static const double pageVerticalPadding = 12.0;
  static const double sectionSpacing = 16.0;
  static const double cardPadding = 16.0;
  static const double cardBorderRadius = 16.0;
  static const double pillBorderRadius = 20.0;

  /// Builds a standardized FinWise card decoration matching Web Portal cards.
  static BoxDecoration cardDecoration({
    Color color = AppColors.surfaceContainerLowest,
    Color borderColor = AppColors.borderNeutral,
    double borderRadius = cardBorderRadius,
    double borderWidth = 1.0,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  /// Centralized [InputDecorationTheme] for consistent form field styling (AIO-66).
  static InputDecorationTheme get inputDecorationTheme {
    final defaultBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(inputBorderRadius),
      borderSide: const BorderSide(color: AppColors.borderNeutral),
    );

    return InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 14,
      ),
      hintStyle: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 14,
      ),
      errorStyle: const TextStyle(
        color: AppColors.error,
        fontSize: 12,
      ),
      border: defaultBorder,
      enabledBorder: defaultBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: AppColors.error, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  /// Builds a reusable [InputDecoration] following FinWise input styling (AIO-66).
  static InputDecoration inputDecoration({
    String? labelText,
    String? hintText,
    String? helperText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
    );
  }

  /// Default light Material 3 [ThemeData] (`useMaterial3: true`) seeded from
  /// [AppColors.primary] and [AppColors.secondary] with [AppColors.surface]
  /// scaffold styling.
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardBorderRadius),
          side: const BorderSide(color: AppColors.borderNeutral),
        ),
      ),
      // Inter typography scale applied app-wide via GoogleFonts
      textTheme: GoogleFonts.interTextTheme(),
      inputDecorationTheme: inputDecorationTheme,
    );
  }

  static ThemeData get darkTheme {
    const darkCanvas = Color(0xFF0B1120);
    const darkCard = Color(0xFF131C31);
    const darkBorder = Color(0xFF1E293B);
    const darkInputFill = Color(0xFF1E293B);

    final darkInputTheme = InputDecorationTheme(
      filled: true,
      fillColor: darkInputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
      labelStyle: const TextStyle(color: Color(0xFFCBD5E1)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: AppColors.primaryFixedDim, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: Color(0xFFFB7185), width: 1.5),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: darkCanvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        primary: AppColors.primaryFixedDim,
        secondary: AppColors.secondaryFixed,
        surface: darkCard,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkCanvas,
        foregroundColor: Color(0xFFF1F5F9),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardBorderRadius),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0F172A),
        selectedItemColor: AppColors.primaryFixedDim,
        unselectedItemColor: Color(0xFF94A3B8),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: darkCard,
        surfaceTintColor: Colors.transparent,
      ),
      dividerColor: darkBorder,
      textTheme: GoogleFonts.interTextTheme(
        ThemeData(brightness: Brightness.dark).textTheme,
      ).apply(
        bodyColor: const Color(0xFFF1F5F9),
        displayColor: const Color(0xFFF8FAFC),
      ),
      inputDecorationTheme: darkInputTheme,
    );
  }
}
