import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Camera permission lifecycle states for the Smart Receipt AI scanner (AIO-166).
enum ScannerPermissionStatus {
  granted,
  prompt,
  denied,
  permanentlyDenied,
  cameraUnavailable,
}

/// Maps platform camera/picker errors into actionable [ScannerPermissionStatus].
ScannerPermissionStatus classifyCameraPermissionError(Object error) {
  final msg = error.toString().toLowerCase();
  if (msg.contains('permanently') ||
      msg.contains('restricted') ||
      msg.contains('settings') ||
      msg.contains('notallowederror')) {
    return ScannerPermissionStatus.permanentlyDenied;
  }
  if (msg.contains('camera_access_denied') ||
      msg.contains('permission') ||
      msg.contains('denied')) {
    return ScannerPermissionStatus.denied;
  }
  if (msg.contains('no_available_camera') ||
      msg.contains('unavailable') ||
      msg.contains('notfounderror') ||
      msg.contains('no camera')) {
    return ScannerPermissionStatus.cameraUnavailable;
  }
  return ScannerPermissionStatus.denied;
}

/// Actionable guidance banner shown when camera permission is denied, blocked,
/// or no camera hardware is available (AIO-166).
class ScannerPermissionGuidanceCard extends StatelessWidget {
  final ScannerPermissionStatus status;
  final VoidCallback onRetryCamera;
  final VoidCallback onUploadInstead;
  final VoidCallback? onDismiss;

  const ScannerPermissionGuidanceCard({
    super.key,
    required this.status,
    required this.onRetryCamera,
    required this.onUploadInstead,
    this.onDismiss,
  });

  String get _title {
    switch (status) {
      case ScannerPermissionStatus.granted:
      case ScannerPermissionStatus.prompt:
        return 'Camera Access Ready';
      case ScannerPermissionStatus.denied:
        return 'Camera Permission Needed';
      case ScannerPermissionStatus.permanentlyDenied:
        return 'Camera Permission Blocked in Settings';
      case ScannerPermissionStatus.cameraUnavailable:
        return 'Camera Unavailable on This Device';
    }
  }

  String get _description {
    switch (status) {
      case ScannerPermissionStatus.granted:
      case ScannerPermissionStatus.prompt:
        return 'FinWise uses your camera only when scanning a receipt. Images are never shared without your confirmation.';
      case ScannerPermissionStatus.denied:
        return 'Allow camera access so Smart Receipt AI can capture your receipt directly, or upload an existing photo or PDF instead.';
      case ScannerPermissionStatus.permanentlyDenied:
        return 'Camera access was permanently denied. Enable Camera under Device Settings > Apps > FinWise > Permissions, or upload a receipt photo.';
      case ScannerPermissionStatus.cameraUnavailable:
        return 'No active camera was detected. You can still upload a receipt image or PDF from your gallery or files.';
    }
  }

  List<String> get _steps {
    switch (status) {
      case ScannerPermissionStatus.permanentlyDenied:
        return const [
          '1. Open your device Settings > Apps > FinWise.',
          '2. Tap Permissions > Camera and select "Allow while using app".',
          '3. Return here and tap "Try Camera Again", or use Upload Receipt.',
        ];
      case ScannerPermissionStatus.denied:
        return const [
          '1. Tap "Try Camera Again" and choose "Allow" when prompted.',
          '2. Or tap "Upload Receipt Instead" to pick a saved image or PDF.',
        ];
      case ScannerPermissionStatus.cameraUnavailable:
        return const [
          '1. Verify no other app is locking the camera.',
          '2. Tap "Upload Receipt Instead" to scan from your gallery or files.',
        ];
      case ScannerPermissionStatus.granted:
      case ScannerPermissionStatus.prompt:
        return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBlocked = status == ScannerPermissionStatus.permanentlyDenied;
    final accent = isBlocked ? AppColors.alertCoral : AppColors.primary;
    final bg = isBlocked
        ? AppColors.alertCoralSubtle.withValues(alpha: 0.45)
        : AppColors.primary.withValues(alpha: 0.06);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isBlocked ? Icons.no_photography : Icons.camera_alt_outlined,
                color: accent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              if (onDismiss != null)
                IconButton(
                  tooltip: 'Dismiss permission guidance',
                  icon: const Icon(Icons.close, size: 16),
                  visualDensity: VisualDensity.compact,
                  onPressed: onDismiss,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _description,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          if (_steps.isNotEmpty) ...[
            const SizedBox(height: 8),
            ..._steps.map(
              (step) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  step,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (status != ScannerPermissionStatus.cameraUnavailable)
                FilledButton.icon(
                  onPressed: onRetryCamera,
                  icon: const Icon(Icons.camera_alt, size: 15),
                  label: const Text('Try Camera Again',
                      style: TextStyle(fontSize: 12)),
                ),
              OutlinedButton.icon(
                onPressed: onUploadInstead,
                icon: const Icon(Icons.upload_file, size: 15),
                label: const Text('Upload Receipt Instead',
                    style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens a quick modal dialog explaining receipt camera permissions & recovery steps.
Future<void> showScannerPermissionHelpDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.verified_user_outlined, color: AppColors.primary),
          SizedBox(width: 8),
          Expanded(
            child: Text('Camera & Storage Permissions',
                style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Why FinWise asks for Camera access:',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(
            '• Captures receipt photos directly inside Smart Receipt AI.\n'
            '• Photos are only sent for extraction when you confirm a scan.',
            style: TextStyle(fontSize: 12, height: 1.4),
          ),
          SizedBox(height: 12),
          Text(
            'If camera access is blocked:',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(
            '1. Open Device Settings > Apps > FinWise > Permissions.\n'
            '2. Allow Camera access while using the app.\n'
            '3. Alternatively, use "Upload Receipt" to pick a photo or PDF.',
            style: TextStyle(fontSize: 12, height: 1.4),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Got It'),
        ),
      ],
    ),
  );
}
