import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Silky 60fps GPU-accelerated circular reveal overlay for Light <-> Dark theme
/// switching (Telegram / iOS-style expanding wave originating from the tapped
/// theme toggle button).
///
/// Captures a single raster snapshot of the outgoing theme via [RepaintBoundary],
/// swaps the theme underneath immediately, and smoothly clips away the old
/// snapshot with an expanding circle so the live widget tree never re-layouts
/// per frame during the animation.
class ThemeRevealHost extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;

  const ThemeRevealHost({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 440),
    this.curve = const Cubic(0.22, 1.0, 0.36, 1.0),
  });

  /// Triggers a circular reveal theme transition if a [ThemeRevealHost] is
  /// mounted above [context] and animations are enabled; otherwise falls back
  /// cleanly to [fallbackSwitch] (or [onSwitch]).
  static Future<void> transition(
    BuildContext context, {
    BuildContext? originContext,
    Offset? originOffset,
    required Future<void> Function() onSwitch,
    Future<void> Function()? fallbackSwitch,
    VoidCallback? onComplete,
  }) async {
    final hostState = context.findAncestorStateOfType<ThemeRevealHostState>();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    if (hostState == null || disableAnimations) {
      await (fallbackSwitch ?? onSwitch)();
      onComplete?.call();
      return;
    }

    await hostState.runReveal(
      originContext: originContext ?? context,
      originOffset: originOffset,
      onSwitch: onSwitch,
      fallbackSwitch: fallbackSwitch,
      onComplete: onComplete,
    );
  }

  @override
  State<ThemeRevealHost> createState() => ThemeRevealHostState();
}

class ThemeRevealHostState extends State<ThemeRevealHost>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundaryKey = GlobalKey();
  late final AnimationController _controller;
  late CurvedAnimation _curvedAnimation;

  ui.Image? _oldSnapshot;
  Offset _origin = Offset.zero;
  double _maxRadius = 0;
  bool _isAnimating = false;
  VoidCallback? _pendingOnComplete;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _curvedAnimation = CurvedAnimation(parent: _controller, curve: widget.curve);
    _controller.addStatusListener(_handleStatus);
  }

  @override
  void didUpdateWidget(covariant ThemeRevealHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.curve != widget.curve) {
      _curvedAnimation.dispose();
      _curvedAnimation =
          CurvedAnimation(parent: _controller, curve: widget.curve);
    }
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      _finishAndDisposeSnapshot();
    }
  }

  void _finishAndDisposeSnapshot() {
    final old = _oldSnapshot;
    final done = _pendingOnComplete;
    _oldSnapshot = null;
    _pendingOnComplete = null;
    if (mounted && _isAnimating) {
      setState(() => _isAnimating = false);
    } else {
      _isAnimating = false;
    }
    old?.dispose();
    done?.call();
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatus);
    _curvedAnimation.dispose();
    _controller.dispose();
    _oldSnapshot?.dispose();
    _oldSnapshot = null;
    super.dispose();
  }

  Offset _resolveOrigin({
    required Size hostSize,
    BuildContext? originContext,
    Offset? originOffset,
  }) {
    if (originOffset != null) return originOffset;

    final hostRenderObj = _boundaryKey.currentContext?.findRenderObject();
    final originRenderObj = originContext?.findRenderObject();
    if (hostRenderObj is RenderBox &&
        originRenderObj is RenderBox &&
        hostRenderObj.hasSize &&
        originRenderObj.hasSize) {
      try {
        final globalCenter = originRenderObj.localToGlobal(
          originRenderObj.size.center(Offset.zero),
        );
        return hostRenderObj.globalToLocal(globalCenter);
      } catch (_) {}
    }

    // Default near top-right header theme toggle
    return Offset(math.max(0, hostSize.width - 68), 32);
  }

  double _computeMaxRadius(Offset origin, Size size) {
    final dx = math.max(origin.dx, size.width - origin.dx);
    final dy = math.max(origin.dy, size.height - origin.dy);
    return math.sqrt(dx * dx + dy * dy) + 8.0;
  }

  Future<void> runReveal({
    BuildContext? originContext,
    Offset? originOffset,
    required Future<void> Function() onSwitch,
    Future<void> Function()? fallbackSwitch,
    VoidCallback? onComplete,
  }) async {
    if (!mounted) return;

    // Cleanly cancel any in-flight reveal on rapid taps
    if (_controller.isAnimating || _oldSnapshot != null) {
      _controller.stop();
      _finishAndDisposeSnapshot();
    }

    final renderObject = _boundaryKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary || !renderObject.hasSize) {
      await (fallbackSwitch ?? onSwitch)();
      onComplete?.call();
      return;
    }

    final hostSize = renderObject.size;
    if (hostSize.isEmpty) {
      await (fallbackSwitch ?? onSwitch)();
      onComplete?.call();
      return;
    }

    ui.Image? snapshot;
    try {
      // Cap pixelRatio at 2.0 to keep raster capture instant (~4ms) on 3x devices
      final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
      final captureRatio = dpr.clamp(1.0, 2.0);
      snapshot = await renderObject.toImage(pixelRatio: captureRatio);
    } catch (_) {
      snapshot = null;
    }

    if (!mounted) {
      snapshot?.dispose();
      return;
    }

    if (snapshot == null) {
      await (fallbackSwitch ?? onSwitch)();
      onComplete?.call();
      return;
    }

    final origin = _resolveOrigin(
      hostSize: hostSize,
      originContext: originContext,
      originOffset: originOffset,
    );
    final maxRadius = _computeMaxRadius(origin, hostSize);

    setState(() {
      _oldSnapshot = snapshot;
      _origin = origin;
      _maxRadius = maxRadius;
      _isAnimating = true;
      _pendingOnComplete = onComplete;
    });

    // Trigger underlying theme swap synchronously on this frame while
    // SharedPreferences persists asynchronously in the background, then start
    // the circular reveal immediately on the next vsync frame with zero stall.
    final switchFuture = onSwitch();
    _controller.forward(from: 0.0);
    await switchFuture;
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _oldSnapshot;
    final showOverlay = _isAnimating && snapshot != null;

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          key: _boundaryKey,
          child: widget.child,
        ),
        if (showOverlay)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _curvedAnimation,
              builder: (context, child) {
                final progress = _curvedAnimation.value.clamp(0.0, 1.0);
                final radius = _maxRadius * progress;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipPath(
                      clipper: _InvertedCircleRevealClipper(
                        origin: _origin,
                        radius: radius,
                      ),
                      child: child,
                    ),
                    CustomPaint(
                      painter: _RevealWaveRingPainter(
                        origin: _origin,
                        radius: radius,
                        opacity: (1.0 - progress) * 0.28,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                );
              },
              child: RawImage(
                image: snapshot,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
      ],
    );
  }
}

/// Clips out an expanding circular hole from the full-screen snapshot so the
/// newly themed app smoothly radiates outward from [origin].
class _InvertedCircleRevealClipper extends CustomClipper<Path> {
  final Offset origin;
  final double radius;

  const _InvertedCircleRevealClipper({
    required this.origin,
    required this.radius,
  });

  @override
  Path getClip(Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    if (radius > 0) {
      path.addOval(Rect.fromCircle(center: origin, radius: radius));
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _InvertedCircleRevealClipper oldClipper) {
    return oldClipper.radius != radius || oldClipper.origin != origin;
  }
}

/// Subtle soft-glow wave ring along the expanding reveal edge.
class _RevealWaveRingPainter extends CustomPainter {
  final Offset origin;
  final double radius;
  final double opacity;
  final Color color;

  const _RevealWaveRingPainter({
    required this.origin,
    required this.radius,
    required this.opacity,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (radius <= 0 || opacity <= 0.005) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = color.withValues(alpha: opacity);
    canvas.drawCircle(origin, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _RevealWaveRingPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.opacity != opacity ||
        oldDelegate.origin != origin ||
        oldDelegate.color != color;
  }
}
