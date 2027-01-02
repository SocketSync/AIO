import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Silky 60fps GPU-accelerated gradual cross-dissolve overlay for Light <-> Dark
/// theme switching.
///
/// Captures a single raster snapshot of the outgoing theme via [RepaintBoundary],
/// swaps the theme underneath immediately, and smoothly dissolves the old theme
/// snapshot from opacity `1.0 -> 0.0` over 420ms (`Curves.easeInOutCubic`) so
/// every card, gradient, chart, icon, and bottom bar transitions gradually with
/// zero harsh cut or widget-tree jank.
///
/// If raster capture is unavailable (e.g. headless tests or cross-origin image
/// restrictions on Web), gracefully falls back to [MaterialApp]'s native 420ms
/// `AnimatedTheme` + `AppSemanticColors.lerp` gradual color morph.
class ThemeRevealHost extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;

  const ThemeRevealHost({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 420),
    this.curve = Curves.easeInOutCubic,
  });

  /// Triggers a smooth gradual theme dissolve if a [ThemeRevealHost] is mounted
  /// above [context] and animations are enabled; otherwise falls back cleanly
  /// to [fallbackSwitch] (or [onSwitch]).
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

    await hostState.runDissolve(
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

  Future<void> runDissolve({
    required Future<void> Function() onSwitch,
    Future<void> Function()? fallbackSwitch,
    VoidCallback? onComplete,
  }) async {
    if (!mounted) return;

    // Cleanly cancel any in-flight dissolve on rapid taps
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
      final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
      final captureRatio = math.min(math.max(dpr, 1.0), 2.0);
      snapshot = await renderObject.toImage(pixelRatio: captureRatio);
    } catch (_) {
      snapshot = null;
    }

    if (!mounted) {
      snapshot?.dispose();
      return;
    }

    if (snapshot == null) {
      // Fallback: AnimatedTheme + AppSemanticColors.lerp smoothly morphs over 420ms
      await (fallbackSwitch ?? onSwitch)();
      onComplete?.call();
      return;
    }

    setState(() {
      _oldSnapshot = snapshot;
      _isAnimating = true;
      _pendingOnComplete = onComplete;
    });

    // Trigger theme swap synchronously while SharedPreferences persists async,
    // and start the gradual dissolve immediately on the very next vsync frame.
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
                final remaining =
                    (1.0 - _curvedAnimation.value).clamp(0.0, 1.0);
                return Opacity(
                  opacity: remaining,
                  child: child,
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
