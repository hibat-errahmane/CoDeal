import 'package:flutter/material.dart';

import 'package:codeal/core/models/return_result.dart';
import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/core/widgets/my_snack_bar.dart';

/// Button that disables itself and shows a spinner while an async action runs,
/// then reports the returned [ReturnResult] as a snackbar.
class MyProgressButton extends StatefulWidget {
  final String label;

  /// 'action' (primary), 'danger' (red) or 'silent' (no snackbar).
  final String buttonType;

  final Future<ReturnResult> Function() onPressed;

  /// Stretch the button to the full width of its parent.
  final bool expand;

  /// Set to false when the caller shows its own feedback (e.g. dialogs).
  final bool showFeedback;

  const MyProgressButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.buttonType = 'action',
    this.expand = false,
    this.showFeedback = true,
  });

  @override
  State<MyProgressButton> createState() => _MyProgressButtonState();
}

class _MyProgressButtonState extends State<MyProgressButton> {
  bool _isLoading = false;

  bool get _isDanger => widget.buttonType == 'danger';

  @override
  Widget build(BuildContext context) {
    final accentColor = _isDanger ? AppColors.danger : AppColors.primary;

    final button = FilledButton(
      onPressed: _isLoading ? null : _handlePress,
      style: FilledButton.styleFrom(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        disabledBackgroundColor: accentColor.withValues(alpha: 0.6),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: _isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : Text(
              widget.label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
    );

    return widget.expand
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }

  Future<void> _handlePress() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final result = await widget.onPressed();

      if (!mounted) return;

      if (widget.showFeedback &&
          widget.buttonType != 'silent' &&
          result.message.isNotEmpty) {
        if (result.state) {
          MySnackBar.success(context, result.message);
        } else {
          MySnackBar.error(context, result.message);
        }
      }
    } catch (error) {
      if (mounted) {
        MySnackBar.error(context, 'Operation failed: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
