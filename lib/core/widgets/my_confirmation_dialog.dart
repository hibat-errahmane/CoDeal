import 'package:flutter/material.dart';

import 'package:codeal/core/models/return_result.dart';
import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/core/widgets/my_progress_button.dart';

/// Reusable confirmation dialog for critical actions (delete, leave, etc.).
class MyConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;

  /// 'confirm', 'delete' or 'danger'.
  final String dialogType;

  final String? confirmLabel;
  final String cancelLabel;

  /// Runs the action. The dialog closes with the returned result, so the caller
  /// can also inspect it if needed.
  final Future<ReturnResult> Function() onConfirm;

  final VoidCallback? onClose;

  const MyConfirmationDialog({
    super.key,
    this.dialogType = 'confirm',
    required this.title,
    required this.message,
    required this.onConfirm,
    this.onClose,
    this.confirmLabel,
    this.cancelLabel = 'Cancel',
  });

  bool get _isDanger => dialogType == 'delete' || dialogType == 'danger';

  @override
  Widget build(BuildContext context) {
    final accentColor = _isDanger ? AppColors.danger : AppColors.primary;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _isDanger ? Icons.warning_amber_rounded : Icons.info_outline,
                  color: accentColor,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              message,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    onClose?.call();
                    Navigator.of(context).pop();
                  },
                  child: Text(cancelLabel),
                ),
                const SizedBox(width: 12),
                MyProgressButton(
                  label: confirmLabel ?? (_isDanger ? 'Delete' : 'Confirm'),
                  buttonType: _isDanger ? 'danger' : 'action',
                  showFeedback: false,
                  onPressed: () async {
                    final result = await onConfirm();
                    if (context.mounted) {
                      Navigator.of(context).pop(result);
                    }
                    return result;
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
