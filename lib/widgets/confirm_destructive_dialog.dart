import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Reusable confirmation dialog protecting irreversible/destructive operations
/// with danger styling, consequence bullets, and optional typed phrase gating
/// (AIO-190).
class ConfirmDestructiveDialog extends StatefulWidget {
  final String title;
  final String message;
  final List<String> consequences;
  final String confirmLabel;
  final String cancelLabel;
  final String? requiredConfirmationText;
  final IconData icon;

  const ConfirmDestructiveDialog({
    super.key,
    required this.title,
    required this.message,
    this.consequences = const [],
    this.confirmLabel = 'Confirm Delete',
    this.cancelLabel = 'Cancel',
    this.requiredConfirmationText,
    this.icon = Icons.warning_amber_rounded,
  });

  /// Presents [ConfirmDestructiveDialog] and resolves to `true` only when the
  /// user explicitly confirms.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    List<String> consequences = const [],
    String confirmLabel = 'Confirm Delete',
    String cancelLabel = 'Cancel',
    String? requiredConfirmationText,
    IconData icon = Icons.warning_amber_rounded,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ConfirmDestructiveDialog(
        title: title,
        message: message,
        consequences: consequences,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        requiredConfirmationText: requiredConfirmationText,
        icon: icon,
      ),
    );
    return result == true;
  }

  @override
  State<ConfirmDestructiveDialog> createState() =>
      _ConfirmDestructiveDialogState();
}

class _ConfirmDestructiveDialogState extends State<ConfirmDestructiveDialog> {
  final TextEditingController _phraseController = TextEditingController();
  bool _matchesRequiredPhrase = true;

  @override
  void initState() {
    super.initState();
    final requiredPhrase = widget.requiredConfirmationText?.trim();
    _matchesRequiredPhrase = requiredPhrase == null || requiredPhrase.isEmpty;
    if (!_matchesRequiredPhrase) {
      _phraseController.addListener(_onPhraseChanged);
    }
  }

  void _onPhraseChanged() {
    final expected = (widget.requiredConfirmationText ?? '').trim().toUpperCase();
    final actual = _phraseController.text.trim().toUpperCase();
    final matches = actual == expected;
    if (matches != _matchesRequiredPhrase) {
      setState(() => _matchesRequiredPhrase = matches);
    }
  }

  @override
  void dispose() {
    _phraseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requiredPhrase = widget.requiredConfirmationText?.trim();
    final needsPhrase = requiredPhrase != null && requiredPhrase.isNotEmpty;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: CircleAvatar(
        radius: 26,
        backgroundColor: AppColors.alertCoralSubtle,
        child: Icon(widget.icon, color: AppColors.alertCoral, size: 28),
      ),
      title: Text(
        widget.title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.message,
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            if (widget.consequences.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.alertCoralSubtle.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.alertCoral.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: widget.consequences
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '• ',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.alertCoral,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  item,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.onSurface,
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
            ],
            if (needsPhrase) ...[
              const SizedBox(height: 12),
              Text(
                'Type "$requiredPhrase" to confirm:',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                key: const Key('confirm_destructive_phrase_input'),
                controller: _phraseController,
                decoration: InputDecoration(
                  hintText: requiredPhrase,
                  isDense: true,
                ),
              ),
            ],
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.end,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(
          onPressed: _matchesRequiredPhrase
              ? () => Navigator.of(context).pop(true)
              : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.alertCoral,
            foregroundColor: Colors.white,
          ),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
