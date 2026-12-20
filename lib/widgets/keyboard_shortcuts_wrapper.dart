import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Intent triggered when pressing Escape to dismiss an overlay or modal.
class DismissViewIntent extends Intent {
  const DismissViewIntent();
}

/// Intent triggered when pressing Ctrl+Enter / Cmd+Enter to submit a form.
class SubmitViewIntent extends Intent {
  const SubmitViewIntent();
}

/// Intent triggered when pressing `/` outside a text input to focus search.
class FocusSearchIntent extends Intent {
  const FocusSearchIntent();
}

/// Compact badge displaying a desktop/web keyboard shortcut hint (AIO-193).
class KeyboardHintBadge extends StatelessWidget {
  final String keysLabel;
  final String? description;

  const KeyboardHintBadge({
    super.key,
    required this.keysLabel,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Text(
            keysLabel,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (description != null && description!.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text(
            description!,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

/// Wraps web and desktop views with predictable [OrderedTraversalPolicy] tab
/// order and global keyboard shortcuts: `Esc` to close/back, `Ctrl+Enter` or
/// `Cmd+Enter` to submit, and `/` to jump to search when not typing in an input
/// (AIO-193).
class KeyboardShortcutsWrapper extends StatelessWidget {
  final Widget child;
  final VoidCallback? onEscape;
  final VoidCallback? onSubmit;
  final VoidCallback? onFocusSearch;
  final bool autofocus;

  const KeyboardShortcutsWrapper({
    super.key,
    required this.child,
    this.onEscape,
    this.onSubmit,
    this.onFocusSearch,
    this.autofocus = false,
  });

  bool _isEditableFocused() {
    final primary = FocusManager.instance.primaryFocus;
    final ctx = primary?.context;
    if (ctx == null) return false;
    return ctx.widget is EditableText ||
        ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  @override
  Widget build(BuildContext context) {
    final shortcuts = <ShortcutActivator, Intent>{
      if (onEscape != null)
        const SingleActivator(LogicalKeyboardKey.escape): const DismissViewIntent(),
      if (onSubmit != null) ...{
        const SingleActivator(LogicalKeyboardKey.enter, control: true):
            const SubmitViewIntent(),
        const SingleActivator(LogicalKeyboardKey.enter, meta: true):
            const SubmitViewIntent(),
      },
      if (onFocusSearch != null)
        const SingleActivator(LogicalKeyboardKey.slash): const FocusSearchIntent(),
    };

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Shortcuts(
        shortcuts: shortcuts,
        child: Actions(
          actions: <Type, Action<Intent>>{
            DismissViewIntent: CallbackAction<DismissViewIntent>(
              onInvoke: (_) {
                onEscape?.call();
                return null;
              },
            ),
            SubmitViewIntent: CallbackAction<SubmitViewIntent>(
              onInvoke: (_) {
                onSubmit?.call();
                return null;
              },
            ),
            FocusSearchIntent: CallbackAction<FocusSearchIntent>(
              onInvoke: (_) {
                if (!_isEditableFocused()) {
                  onFocusSearch?.call();
                }
                return null;
              },
            ),
          },
          child: Focus(
            autofocus: autofocus,
            child: child,
          ),
        ),
      ),
    );
  }
}
