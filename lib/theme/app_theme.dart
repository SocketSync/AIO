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

  // Unified Global Fintech Obsidian-Graphite Dark Mode palette (WCAG AAA contrast)
  static const Color darkCanvas = Color(0xFF0A0B0F);
  static const Color darkCard = Color(0xFF161820);
  static const Color darkBorder = Color(0xFF2A2E3D);
  static const Color darkSurfaceHigh = Color(0xFF1F222D);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextMuted = Color(0xFFA3AEBF);
}

/// Centralized semantic theme tokens (Single Source of Truth for Light & Dark).
///
/// Consumed via `context.semanticColors` so UI widgets never hardcode hex colors
/// or scatter ad-hoc `isDark ? ... : ...` branches.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color textPrimary;
  final Color textSecondary;
  final Color textExpense;
  final Color textIncome;
  final Color accentPrimary;
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color borderSubtle;
  final Color trackBackground;
  final Color badgeBg;
  final Color badgeText;
  final Color badgeIncomeBg;
  final Color badgeExpenseBg;
  final Color chipBg;
  final Color chipText;
  final Color chipBorder;

  const AppSemanticColors({
    required this.textPrimary,
    required this.textSecondary,
    required this.textExpense,
    required this.textIncome,
    required this.accentPrimary,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.borderSubtle,
    required this.trackBackground,
    required this.badgeBg,
    required this.badgeText,
    required this.badgeIncomeBg,
    required this.badgeExpenseBg,
    required this.chipBg,
    required this.chipText,
    required this.chipBorder,
  });

  static const AppSemanticColors light = AppSemanticColors(
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textExpense: Color(0xFFDC2626),
    textIncome: Color(0xFF059669),
    accentPrimary: Color(0xFF00236F),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF4F3FA),
    borderSubtle: Color(0xFFE2E8F0),
    trackBackground: Color(0xFFE2E8F0),
    badgeBg: Color(0xFFF1F5F9),
    badgeText: Color(0xFF334155),
    badgeIncomeBg: Color(0xFFD1FAE5),
    badgeExpenseBg: Color(0xFFFEE2E2),
    chipBg: Color(0x1400236F),
    chipText: Color(0xFF00236F),
    chipBorder: Color(0x3300236F),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFA3AEBF),
    textExpense: Color(0xFFF87171),
    textIncome: Color(0xFF34D399),
    accentPrimary: Color(0xFF7CB4FF),
    surfaceCard: Color(0xFF161820),
    surfaceElevated: Color(0xFF1F222D),
    borderSubtle: Color(0xFF2A2E3D),
    trackBackground: Color(0xFF252936),
    badgeBg: Color(0xFF252936),
    badgeText: Color(0xFFE2E8F0),
    badgeIncomeBg: Color(0x2810B981),
    badgeExpenseBg: Color(0x28F43F5E),
    chipBg: Color(0x2660A5FA),
    chipText: Color(0xFF93C5FD),
    chipBorder: Color(0x4560A5FA),
  );

  @override
  AppSemanticColors copyWith({
    Color? textPrimary,
    Color? textSecondary,
    Color? textExpense,
    Color? textIncome,
    Color? accentPrimary,
    Color? surfaceCard,
    Color? surfaceElevated,
    Color? borderSubtle,
    Color? trackBackground,
    Color? badgeBg,
    Color? badgeText,
    Color? badgeIncomeBg,
    Color? badgeExpenseBg,
    Color? chipBg,
    Color? chipText,
    Color? chipBorder,
  }) {
    return AppSemanticColors(
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textExpense: textExpense ?? this.textExpense,
      textIncome: textIncome ?? this.textIncome,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      trackBackground: trackBackground ?? this.trackBackground,
      badgeBg: badgeBg ?? this.badgeBg,
      badgeText: badgeText ?? this.badgeText,
      badgeIncomeBg: badgeIncomeBg ?? this.badgeIncomeBg,
      badgeExpenseBg: badgeExpenseBg ?? this.badgeExpenseBg,
      chipBg: chipBg ?? this.chipBg,
      chipText: chipText ?? this.chipText,
      chipBorder: chipBorder ?? this.chipBorder,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textExpense: Color.lerp(textExpense, other.textExpense, t)!,
      textIncome: Color.lerp(textIncome, other.textIncome, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      trackBackground: Color.lerp(trackBackground, other.trackBackground, t)!,
      badgeBg: Color.lerp(badgeBg, other.badgeBg, t)!,
      badgeText: Color.lerp(badgeText, other.badgeText, t)!,
      badgeIncomeBg: Color.lerp(badgeIncomeBg, other.badgeIncomeBg, t)!,
      badgeExpenseBg: Color.lerp(badgeExpenseBg, other.badgeExpenseBg, t)!,
      chipBg: Color.lerp(chipBg, other.chipBg, t)!,
      chipText: Color.lerp(chipText, other.chipText, t)!,
      chipBorder: Color.lerp(chipBorder, other.chipBorder, t)!,
    );
  }
}

extension AppSemanticColorsContext on BuildContext {
  AppSemanticColors get semanticColors {
    final theme = Theme.of(this);
    return theme.extension<AppSemanticColors>() ??
        (theme.brightness == Brightness.dark
            ? AppSemanticColors.dark
            : AppSemanticColors.light);
  }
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

  /// Cached Light Material 3 [ThemeData] (built once to eliminate rebuild jank).
  static final ThemeData lightTheme = _buildLightTheme();

  /// Cached Dark Material 3 [ThemeData] (built once to eliminate rebuild jank).
  static final ThemeData darkTheme = _buildDarkTheme();

  static ThemeData _buildLightTheme() {
    final baseText = GoogleFonts.interTextTheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.surface,
      canvasColor: AppColors.surface,
      extensions: const <ThemeExtension<dynamic>>[
        AppSemanticColors.light,
      ],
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

  static ThemeData _buildDarkTheme() {
    const darkCanvas = AppColors.darkCanvas;
    const darkCard = AppColors.darkCard;
    const darkBorder = AppColors.darkBorder;
    const darkInputFill = Color(0xFF11131A);

    final darkInputTheme = InputDecorationTheme(
      filled: true,
      fillColor: darkInputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: AppColors.darkTextMuted),
      labelStyle: const TextStyle(color: Color(0xFFD0D7E3)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: Color(0xFF34394A)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: Color(0xFF34394A)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputBorderRadius),
        borderSide: const BorderSide(color: Color(0xFF7CB4FF), width: 1.5),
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
      extensions: const <ThemeExtension<dynamic>>[
        AppSemanticColors.dark,
      ],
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
