import 'package:finwise_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AIO-317: AppTheme caches lightTheme and darkTheme with paired AppSemanticColors tokens', () {
    expect(identical(AppTheme.lightTheme, AppTheme.lightTheme), isTrue);
    expect(identical(AppTheme.darkTheme, AppTheme.darkTheme), isTrue);

    final lightSem = AppTheme.lightTheme.extension<AppSemanticColors>();
    final darkSem = AppTheme.darkTheme.extension<AppSemanticColors>();

    expect(lightSem, isNotNull);
    expect(darkSem, isNotNull);
    expect(lightSem!.textPrimary, const Color(0xFF0F172A));
    expect(darkSem!.textPrimary, const Color(0xFFF8FAFC));
    expect(darkSem.accentPrimary, const Color(0xFF7CB4FF));
    expect(darkSem.surfaceCard, const Color(0xFF161820));
    expect(darkSem.surfaceElevated, const Color(0xFF1F222D));

    // Verify high contrast on dark card surfaces (luminance separation)
    expect(darkSem.accentPrimary.computeLuminance(), greaterThan(0.35));
    expect(darkSem.textPrimary.computeLuminance(), greaterThan(0.85));
    expect(darkSem.surfaceCard.computeLuminance(), lessThan(0.05));

    // Verify ThemeExtension lerp transitions smoothly without throwing
    final mid = lightSem.lerp(darkSem, 0.5);
    expect(mid.textPrimary, isNot(equals(lightSem.textPrimary)));
    expect(mid.textPrimary, isNot(equals(darkSem.textPrimary)));
  });

  testWidgets('AIO-317: BuildContext.semanticColors resolves dark/light tokens cleanly',
      (WidgetTester tester) async {
    AppSemanticColors? resolvedDark;
    AppSemanticColors? resolvedLight;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Builder(
          builder: (ctx) {
            resolvedDark = ctx.semanticColors;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(resolvedDark?.accentPrimary, AppSemanticColors.dark.accentPrimary);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (ctx) {
            resolvedLight = ctx.semanticColors;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(resolvedLight?.accentPrimary, AppSemanticColors.light.accentPrimary);
  });
}