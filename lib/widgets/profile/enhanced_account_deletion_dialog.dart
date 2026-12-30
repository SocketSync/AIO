import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Multi-step destructive account deletion dialog requiring both explicit
/// acknowledgment and exact confirmation phrase matching (AIO-242).
class EnhancedAccountDeletionDialog extends StatefulWidget {
  final Future<bool> Function() onConfirmDelete;
  final VoidCallback? onExportData;
  final String? expectedEmail;

  const EnhancedAccountDeletionDialog({
    super.key,
    required this.onConfirmDelete,
    this.onExportData,
    this.expectedEmail,
  });

  @override
  State<EnhancedAccountDeletionDialog> createState() =>
      _EnhancedAccountDeletionDialogState();
}

class _EnhancedAccountDeletionDialogState
    extends State<EnhancedAccountDeletionDialog> {
  final TextEditingController _phraseController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool _acknowledged = false;
  bool _isDeleting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _phraseController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  bool get _requiresEmail =>
      widget.expectedEmail != null && widget.expectedEmail!.trim().isNotEmpty;

  bool get _emailMatches {
    if (!_requiresEmail) return true;
    return _emailController.text.trim().toLowerCase() ==
        widget.expectedEmail!.trim().toLowerCase();
  }

  bool get _canSubmit =>
      !_isDeleting &&
      _acknowledged &&
      _phraseController.text.trim() == 'DELETE' &&
      _emailMatches;

  Future<void> _handleDelete() async {
    if (!_canSubmit) return;
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });
    try {
      final deleted = await widget.onConfirmDelete();
      if (!mounted) return;
      Navigator.of(context).pop(deleted);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = 'Account deletion failed. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
      ),
      icon: const Icon(
        Icons.warning_amber_rounded,
        color: AppColors.alertCoral,
        size: 40,
      ),
      title: const Text('Confirm Permanent Account Deletion'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Deleting your account permanently removes your profile, transactions, receipts, and savings goals.',
              style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
            ),
            if (widget.onExportData != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('export_before_delete_button'),
                onPressed: _isDeleting ? null : widget.onExportData,
                icon: const Icon(Icons.download_outlined, size: 18),
                label: const Text('Export My Data First'),
              ),
            ],
            const SizedBox(height: 12),
            CheckboxListTile(
              key: const Key('delete_ack_checkbox'),
              contentPadding: EdgeInsets.zero,
              value: _acknowledged,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'I understand this action cannot be undone.',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              onChanged: _isDeleting
                  ? null
                  : (checked) => setState(() => _acknowledged = checked ?? false),
            ),
            if (_requiresEmail) ...[
              const SizedBox(height: 8),
              TextField(
                key: const Key('delete_email_field'),
                controller: _emailController,
                enabled: !_isDeleting,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Confirm email (${widget.expectedEmail})',
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
            const SizedBox(height: 8),
            TextField(
              key: const Key('delete_phrase_field'),
              controller: _phraseController,
              enabled: !_isDeleting,
              decoration: const InputDecoration(
                labelText: 'Type DELETE to confirm',
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.alertCoral,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed:
              _isDeleting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('confirm_delete_account_button'),
          onPressed: _canSubmit ? _handleDelete : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.alertCoral,
            foregroundColor: Colors.white,
          ),
          child: _isDeleting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Delete Forever'),
        ),
      ],
    );
  }
}
