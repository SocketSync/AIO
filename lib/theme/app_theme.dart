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

  // Unified Global Fintech Obsidian-Graphite Dark Mode palette (matching Web Portal)
  static const Color darkCanvas = Color(0xFF0B0C10);
  static const Color darkCard = Color(0xFF14151A);
  static const Color darkBorder = Color(0xFF232530);
  static const Color darkSurfaceHigh = Color(0xFF1C1E26);
  static const Color darkTextPrimary = Color(0xFFF5F6FA);
  static const Color darkTextMuted = Color(0xFF868C9E);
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

  static const List<String> _fontFallback = <String>[
    'Noto Sans SC',
    'PingFang SC',
    'Hiragino Sans GB',
    'Microsoft YaHei',
    'Apple Color Emoji',
    'Segoe UI Emoji',
    'Noto Color Emoji',
  ];

  /// Default light Material 3 [ThemeData] (`useMaterial3: true`) seeded from
  /// [AppColors.primary] and [AppColors.secondary] with [AppColors.surface]
  /// scaffold styling.
  static ThemeData get lightTheme {
    final baseText = GoogleFonts.interTextTheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.surface,
      canvasColor: AppColors.surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surfaceContainerLowest,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardBorderRadius),
          side: const BorderSide(color: AppColors.borderNeutral),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceContainerLowest,
        selectedColor: AppColors.primary,
        side: const BorderSide(color: AppColors.borderNeutral),
        labelStyle: const TextStyle(color: AppColors.onSurface, fontSize: 12),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceContainerLowest,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderNeutral),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
      ),
      dividerColor: AppColors.borderNeutral,
      textTheme: baseText.apply(
        bodyColor: AppColors.onSurface,
        displayColor: AppColors.textPrimary,
        fontFamilyFallback: _fontFallback,
      ),
      inputDecorationTheme: inputDecorationTheme,
    );
  }

  static ThemeData get darkTheme {
    const darkCanvas = AppColors.darkCanvas;
    const darkCard = AppColors.darkCard;
    const darkBorder = AppColors.darkBorder;
    const darkInputFill = Color(0xFF101116);

    final darkInputTheme = InputDecorationTheme(
      filled: true,
      fillColor: darkInputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: AppColors.darkTextMuted),
      labelStyle: const TextStyle(color: Color(0xFFB8BDCB)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: Color(0xFF2B2E3B)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: Color(0xFF2B2E3B)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: Color(0xFF60A5FA), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: Color(0xFFFB7185), width: 1.5),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkCanvas,
      canvasColor: darkCanvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        primary: const Color(0xFF60A5FA),
        secondary: const Color(0xFF34D399),
        surface: darkCard,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkCanvas,
        foregroundColor: AppColors.darkTextPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardBorderRadius),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurfaceHigh,
        selectedColor: const Color(0xFF2F6FED),
        side: const BorderSide(color: darkBorder),
        labelStyle: const TextStyle(color: AppColors.darkTextPrimary, fontSize: 12),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0E1015),
        selectedItemColor: Color(0xFF60A5FA),
        unselectedItemColor: AppColors.darkTextMuted,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF13141A),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF2A2D39)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xFF13141A),
        surfaceTintColor: Colors.transparent,
      ),
      dividerColor: darkBorder,
      textTheme: GoogleFonts.interTextTheme(
        ThemeData(brightness: Brightness.dark).textTheme,
      ).apply(
        bodyColor: AppColors.darkTextPrimary,
        displayColor: AppColors.darkTextPrimary,
        fontFamilyFallback: _fontFallback,
      ),
      inputDecorationTheme: darkInputTheme,
    );
  }
}
