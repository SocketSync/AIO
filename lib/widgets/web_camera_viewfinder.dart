import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Responsive web & desktop receipt camera viewfinder frame with corner reticle
/// guides, scanning indicator, and accessible capture/upload controls (AIO-187).
class WebCameraViewfinder extends StatelessWidget {
  final Widget? previewChild;
  final bool isScanning;
  final bool flashEnabled;
  final String statusLabel;
  final VoidCallback? onCapture;
  final VoidCallback? onUploadFile;
  final VoidCallback? onToggleFlash;

  const WebCameraViewfinder({
    super.key,
    this.previewChild,
    this.isScanning = false,
    this.flashEnabled = false,
    this.statusLabel = 'Align receipt inside the frame',
    this.onCapture,
    this.onUploadFile,
    this.onToggleFlash,
  });

  /// Returns `4 / 3` on wide desktop/tablet web viewports and `3 / 4` on mobile.
  static double aspectRatioForWidth(double width) => width >= 600 ? 4 / 3 : 3 / 4;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth =
            constraints.hasBoundedWidth ? constraints.maxWidth : 640.0;
        final isWide = availableWidth >= 600;
        final ratio = aspectRatioForWidth(availableWidth);

        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primaryFixedDim.withValues(alpha: 0.3),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: ratio,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      previewChild ??
                          const ColoredBox(
                            color: Color(0xFF111827),
                            child: Center(
                              child: Icon(
                                Icons.receipt_long_outlined,
                                size: 48,
                                color: Colors.white24,
                              ),
                            ),
                          ),
                      CustomPaint(
                        painter: _CornerReticlePainter(
                          color: isScanning
                              ? AppColors.secondaryFixed
                              : Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        right: 12,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.pillBorderRadius,
                                  ),
                                ),
                                child: Text(
                                  isScanning ? 'Scanning receipt...' : statusLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            if (isWide) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  '4:3 Desktop Frame',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  color: const Color(0xFF0B1120),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        tooltip: flashEnabled ? 'Disable flash' : 'Enable flash',
                        onPressed: onToggleFlash,
                        icon: Icon(
                          flashEnabled ? Icons.flash_on : Icons.flash_off,
                          color: flashEnabled
                              ? AppColors.secondaryFixed
                              : Colors.white70,
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'Capture receipt photo',
                        child: ElevatedButton.icon(
                          onPressed: isScanning ? null : onCapture,
                          icon: const Icon(Icons.camera_alt_outlined, size: 18),
                          label: const Text('Capture'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Upload receipt image',
                        onPressed: onUploadFile,
                        icon: const Icon(
                          Icons.upload_file_outlined,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CornerReticlePainter extends CustomPainter {
  final Color color;

  const _CornerReticlePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const inset = 22.0;
    const arm = 22.0;
    final left = inset;
    final top = inset;
    final right = size.width - inset;
    final bottom = size.height - inset;
    if (right <= left || bottom <= top) return;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(left, top + arm)
        ..lineTo(left, top)
        ..lineTo(left + arm, top),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(right - arm, top)
        ..lineTo(right, top)
        ..lineTo(right, top + arm),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(left, bottom - arm)
        ..lineTo(left, bottom)
        ..lineTo(left + arm, bottom),
      paint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(right - arm, bottom)
        ..lineTo(right, bottom)
        ..lineTo(right, bottom - arm),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerReticlePainter oldDelegate) =>
      oldDelegate.color != color;
}
