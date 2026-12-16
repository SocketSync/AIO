import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// AIO-152: Shimmer-animated skeleton loading placeholders matching the
/// Dashboard layout (Balance Hero, Quick Services, Recent Transactions, Monthly Breakdown).
class DashboardSkeleton extends StatefulWidget {
  const DashboardSkeleton({super.key});

  @override
  State<DashboardSkeleton> createState() => _DashboardSkeletonState();
}

class _DashboardSkeletonState extends State<DashboardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _bone({double? width, required double height, double radius = 8, Color? color}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? AppColors.surfaceContainerHigh.withValues(alpha: _pulse.value),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final onHero = Colors.white.withValues(alpha: _pulse.value * 0.25);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _bone(width: 130, height: 12, radius: 6, color: onHero),
                      _bone(width: 70, height: 20, radius: 12, color: onHero),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _bone(width: 200, height: 34, radius: 10, color: onHero),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(child: _bone(height: 50, radius: 12, color: onHero)),
                      const SizedBox(width: 10),
                      Expanded(child: _bone(height: 50, radius: 12, color: onHero)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: List.generate(
                3,
                (i) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 10 : 0),
                    child: _bone(height: 92, radius: 16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < 4; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderNeutral),
                ),
                child: Row(
                  children: [
                    _bone(width: 40, height: 40, radius: 12),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _bone(width: 140, height: 13),
                          const SizedBox(height: 6),
                          _bone(width: 96, height: 10),
                        ],
                      ),
                    ),
                    _bone(width: 68, height: 15),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
