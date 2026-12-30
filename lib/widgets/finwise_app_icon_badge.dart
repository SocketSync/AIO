import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Vector-drawn FinWise brand app icon badge matching `finwise_app_icon.svg`
/// for consistent rendering across launch, auth, and store preview surfaces (AIO-254).
class FinWiseAppIconBadge extends StatelessWidget {
  final double size;

  const FinWiseAppIconBadge({
    super.key,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.22;
    return Semantics(
      label: 'FinWise app icon',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryContainer,
              AppColors.textPrimary,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.22),
              blurRadius: size * 0.2,
              offset: Offset(0, size * 0.08),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: EdgeInsets.all(size * 0.22),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _bar(size * 0.12, size * 0.22, AppColors.primaryFixedDim),
                  _bar(size * 0.12, size * 0.34, AppColors.secondaryContainer),
                  _bar(size * 0.12, size * 0.48, AppColors.secondaryFixed),
                ],
              ),
            ),
            Positioned(
              top: size * 0.14,
              right: size * 0.14,
              child: Icon(
                Icons.auto_awesome,
                size: size * 0.22,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(double width, double height, Color color) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(width * 0.3),
      ),
    );
  }
}
