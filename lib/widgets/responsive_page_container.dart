import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Centers and constrains page content to the unified [AppTheme.maxContentWidth]
/// (`640.0`) with consistent responsive padding matching the FinWise Web Portal.
class ResponsivePageContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;
  final ScrollPhysics? physics;

  const ResponsivePageContainer({
    super.key,
    required this.child,
    this.maxWidth = AppTheme.maxContentWidth,
    this.padding,
    this.scrollable = true,
    this.physics,
  });

  /// Returns the effective max width based on screen size, falling back to
  /// [maxWidth] on narrow screens. Expands at 768px and 1280px+ for
  /// dual-platform layout parity with the Web Portal.
  static double effectiveMaxWidth(BuildContext context, double defaultMaxWidth) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1280) return 1100.0;
    if (width >= 768) return 880.0;
    return defaultMaxWidth;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveMaxWidth = ResponsivePageContainer.effectiveMaxWidth(
      context,
      maxWidth,
    );
    final content = SizedBox(
      width: double.infinity,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
          child: Padding(
            padding: padding ??
                const EdgeInsets.symmetric(
                  horizontal: AppTheme.pageHorizontalPadding,
                  vertical: AppTheme.pageVerticalPadding,
                ),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    );

    if (!scrollable) return content;

    return SingleChildScrollView(
      physics: physics,
      child: content,
    );
  }
}
