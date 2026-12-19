import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Categorized failure reasons for AI receipt extraction (AIO-169).
enum ReceiptScanFailureReason {
  timeout,
  networkError,
  unreadableImage,
  rateLimited,
  serviceUnavailable,
  unknown,
}

/// Maps an error message string to a [ReceiptScanFailureReason].
ReceiptScanFailureReason classifyReceiptScanError(String? message) {
  final msg = (message ?? '').toLowerCase();
  if (msg.contains('timeout') || msg.contains('took too long')) {
    return ReceiptScanFailureReason.timeout;
  }
  if (msg.contains('network') ||
      msg.contains('offline') ||
      msg.contains('socket') ||
      msg.contains('connection')) {
    return ReceiptScanFailureReason.networkError;
  }
  if (msg.contains('rate limit') ||
      msg.contains('429') ||
      msg.contains('quota')) {
    return ReceiptScanFailureReason.rateLimited;
  }
  if (msg.contains('blurry') ||
      msg.contains('unreadable') ||
      msg.contains('lighting') ||
      msg.contains('malformed')) {
    return ReceiptScanFailureReason.unreadableImage;
  }
  if (msg.contains('unavailable') || msg.contains('503')) {
    return ReceiptScanFailureReason.serviceUnavailable;
  }
  return ReceiptScanFailureReason.unknown;
}

/// Structured retry UI panel shown on receipt scan failure with attempt
/// tracking, rate-limit cooldown, capture tips, and manual fallback (AIO-169).
class ReceiptScanRetryPanel extends StatefulWidget {
  final ReceiptScanFailureReason reason;
  final String? errorMessage;
  final int retryAttempts;
  final int maxAttempts;
  final int cooldownSeconds;
  final VoidCallback onRetry;
  final VoidCallback onBackToCapture;
  final VoidCallback? onEnterManually;

  const ReceiptScanRetryPanel({
    super.key,
    this.reason = ReceiptScanFailureReason.unknown,
    this.errorMessage,
    this.retryAttempts = 0,
    this.maxAttempts = 3,
    this.cooldownSeconds = 0,
    required this.onRetry,
    required this.onBackToCapture,
    this.onEnterManually,
  });

  @override
  State<ReceiptScanRetryPanel> createState() => _ReceiptScanRetryPanelState();
}

class _ReceiptScanRetryPanelState extends State<ReceiptScanRetryPanel> {
  late int _remainingCooldown;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingCooldown = widget.cooldownSeconds;
    _startCooldownIfNeeded();
  }

  @override
  void didUpdateWidget(covariant ReceiptScanRetryPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cooldownSeconds != widget.cooldownSeconds) {
      _timer?.cancel();
      _remainingCooldown = widget.cooldownSeconds;
      _startCooldownIfNeeded();
    }
  }

  void _startCooldownIfNeeded() {
    if (_remainingCooldown <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingCooldown <= 1) {
        timer.cancel();
        setState(() => _remainingCooldown = 0);
      } else {
        setState(() => _remainingCooldown--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _reasonLabel {
    switch (widget.reason) {
      case ReceiptScanFailureReason.timeout:
        return 'Request Timed Out';
      case ReceiptScanFailureReason.networkError:
        return 'Connection Issue';
      case ReceiptScanFailureReason.unreadableImage:
        return 'Image Unclear';
      case ReceiptScanFailureReason.rateLimited:
        return 'AI Busy / Rate Limited';
      case ReceiptScanFailureReason.serviceUnavailable:
        return 'Service Unavailable';
      case ReceiptScanFailureReason.unknown:
        return 'Extraction Interrupted';
    }
  }

  String get _defaultExplanation {
    switch (widget.reason) {
      case ReceiptScanFailureReason.timeout:
        return 'The vision model took longer than expected to process this receipt.';
      case ReceiptScanFailureReason.networkError:
        return 'Could not reach the FinWise receipt scanner service. Check your connection.';
      case ReceiptScanFailureReason.unreadableImage:
        return 'Merchant or total could not be read clearly from this photo.';
      case ReceiptScanFailureReason.rateLimited:
        return 'Too many scan requests were sent in a short time. Please wait a moment.';
      case ReceiptScanFailureReason.serviceUnavailable:
        return 'Receipt extraction service is temporarily unavailable.';
      case ReceiptScanFailureReason.unknown:
        return 'Unable to read receipt image. Please check lighting and try again.';
    }
  }

  List<String> get _tips {
    switch (widget.reason) {
      case ReceiptScanFailureReason.unreadableImage:
      case ReceiptScanFailureReason.unknown:
        return const [
          'Place the receipt on a flat, well-lit surface without shadows.',
          'Ensure the merchant name and final total are fully inside the frame.',
        ];
      case ReceiptScanFailureReason.timeout:
      case ReceiptScanFailureReason.networkError:
        return const [
          'Switch to a stronger Wi-Fi or mobile data connection.',
          'Retry the scan or crop the receipt to reduce upload size.',
        ];
      case ReceiptScanFailureReason.rateLimited:
      case ReceiptScanFailureReason.serviceUnavailable:
        return const [
          'Wait a few seconds before retrying.',
          'You can still enter the transaction manually below.',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final attemptDisplay = (widget.retryAttempts + 1).clamp(1, widget.maxAttempts);
    final reachedMax = widget.retryAttempts >= widget.maxAttempts;
    final canRetry = _remainingCooldown == 0;

    return Container(
      key: const Key('receipt_scan_retry_panel'),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.alertCoralSubtle.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.alertCoral.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.alertCoral.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _reasonLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.alertCoral,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderNeutral),
                ),
                child: Text(
                  'Attempt $attemptDisplay of ${widget.maxAttempts}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Icon(Icons.error_outline,
              color: AppColors.alertCoral, size: 36),
          const SizedBox(height: 10),
          const Text(
            'Receipt Extraction Failed',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.errorMessage ?? _defaultExplanation,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderNeutral),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _tips
                  .map(
                    (tip) => Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ',
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.bold)),
                          Expanded(
                            child: Text(
                              tip,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          if (reachedMax) ...[
            const SizedBox(height: 8),
            const Text(
              'Multiple retries failed. Consider retaking the photo or entering details manually.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.alertCoral,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: canRetry ? widget.onRetry : null,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: Text(
                    canRetry
                        ? 'Retry Scan'
                        : 'Retry in ${_remainingCooldown}s',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onBackToCapture,
                  child: const Text('Back to Capture'),
                ),
              ),
            ],
          ),
          if (widget.onEnterManually != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: widget.onEnterManually,
              icon: const Icon(Icons.edit_note, size: 16),
              label: const Text('Enter Manually'),
            ),
          ],
        ],
      ),
    );
  }
}
