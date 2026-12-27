import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/branding_assets.dart';

/// Material 3 launch splash view adapting cleanly between light and dark themes
/// while displaying the FinWise emblem, name, tagline, and optional status (AIO-255).
class FinWiseSplashView extends StatelessWidget {
  final String? statusMessage;
  final bool showProgress;

  const FinWiseSplashView({
    super.key,
    this.statusMessage,
    this.showProgress = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.textPrimary : AppColors.surface;
    final titleColor = isDark ? Colors.white : AppColors.textPrimary;
    final subtitleColor =
        isDark ? AppColors.primaryFixedDim : AppColors.textMuted;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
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
                        color: AppColors.secondaryFixed.withValues(alpha: 0.25),
                        blurRadius: 28,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.auto_graph_rounded,
                      size: 46,
                      color: AppColors.secondaryFixed,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  BrandingAssets.appName,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  BrandingAssets.tagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: subtitleColor,
                  ),
                ),
                if (showProgress) ...[
                  const SizedBox(height: 36),
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
                if (statusMessage != null && statusMessage!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    statusMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: subtitleColor),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
